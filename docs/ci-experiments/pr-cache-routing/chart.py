"""Render paired fork verdict times and cache applicability on the intake cohort."""
import csv
from collections import defaultdict
import json
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

root = Path(__file__).parent
trials = json.loads((root / "47697433476.json").read_text())
times = defaultdict(dict)
for trial in trials:
    times[trial["pr"]][trial["arm"]] = trial["seconds"]
prs = sorted(times, reverse=True)
assert len(prs) == 5 and all(set(times[pr]) == {"cold", "hit"} for pr in prs)
files = defaultdict(list)
for row in csv.DictReader((root / "routes.csv").open()):
    files[row["pr"]].append(row)

def category(group):
    if any(row["serial_seed"] == "1" for row in group):
        return "Full prefix"
    if any(int(row["covered_seed_modules"]) for row in group):
        return "Partial overlap"
    if any(row["route"] in {"unresolved", "untraced"} for row in group):
        return "Unknown"
    if all(row["route"] == "outside-proof-check" for row in group):
        return "Outside proof check"
    return "No overlap"

from collections import Counter
counts = Counter(map(category, files.values()))
fig, (a, b) = plt.subplots(1, 2, figsize=(11,4.4), gridspec_kw={"width_ratios":[.94,1.35]}, layout="constrained")
fig.suptitle("Who can use one compiled Erdős reduction?", fontsize=17, weight="bold")
cats = ["No overlap","Outside proof check","Unknown","Partial overlap","Full prefix"]
vals = [counts[k] for k in cats]
a.barh(cats,vals,color=["#afb8c2","#afb8c2","#e4b45c","#80b2ac","#247069"])
a.invert_yaxis()
for i,n in enumerate(vals):a.text(n+1.4,i,str(n),va="center",fontsize=10)
a.set_xlim(0,100);a.set_title("100 consecutive upstream PRs",loc="left");a.set_xlabel("PRs")
b.set_title("Same five submitted heads, fresh hosted runners",loc="left")
for i,pr in enumerate(prs):
    c,h=times[pr]["cold"],times[pr]["hit"]
    b.plot([c,h],[i,i],color="#bdc8ce",lw=3)
    b.scatter(c,i,color="#526473",label="Cold" if i==0 else None,zorder=3)
    b.scatter(h,i,color="#087b67",label="Cache hit" if i==0 else None,zorder=3)
    b.text(c+1.5,i,f"{c:.1f}",va="center",size=9)
    b.text(h-1.6,i,f"{h:.1f}",va="center",ha="right",size=9)
b.set_xlim(0,max(v["cold"] for v in times.values())*1.17);b.set_yticks(range(5),["#"+p for p in prs]);b.invert_yaxis()
b.set_xlabel("Seconds from optional restore to kernel verdict")
b.legend(loc="upper center",bbox_to_anchor=(0.5,-.17),ncol=2,frameon=False)
for ax in (a,b):
    ax.spines[["right","left","top"]].set_visible(False)
    ax.grid(axis="x",alpha=.14);ax.set_axisbelow(True);ax.tick_params(axis="both",length=0)
fig.savefig(root/"routing.png",dpi=155,bbox_inches="tight")
