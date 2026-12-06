"""Plot the paired time saved by each fixture change on the two upstream revisions."""
import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

root=Path(__file__).parent
trials=[("Batch PR integration test","batch-hosted.csv","stamp","shared","isolated","batch_pr"),
        ("Site batch integration test","site-hosted.csv","timer","wall","controlled","site_batch")]
with (root/"updated-base.csv").open() as stream:
    updated={(r["fixture"],r["version"]):int(r["fixture_seconds"]) for r in csv.DictReader(stream)}
fig,ax=plt.subplots(figsize=(8.7,3.8))
fig.subplots_adjust(left=.30,right=.96,top=.75,bottom=.26)
fig.suptitle("Seconds saved on each complete integration test",x=.035,ha="left",weight="bold",size=17)
fig.text(.035,.83,"Each marker compares two fresh GitHub-hosted runners on identical production code.",size=10,color="#49606d")
for i,(label,filename,key,before,after,fixture) in enumerate(trials):
    with (root/filename).open() as stream:
        values={(r["pair"],r[key]):int(r["fixture_s"]) for r in csv.DictReader(stream)}
    first=[values[str(pair),before]-values[str(pair),after] for pair in range(2)]
    last=updated[fixture,"original"]-updated[fixture,"revised"]
    for delta,dy,color,marker in [(first[0],-.19,"#66828e","o"),(first[1],.19,"#66828e","o"),(last,0,"#067068","D")]:
        ax.scatter(delta,i+dy,s=70,color=color,marker=marker,zorder=3)
        ax.annotate(f"{delta}s",(delta,i+dy),xytext=(8,0),textcoords="offset points",va="center",size=10,color=color)
ax.set_yticks(range(2),[t[0] for t in trials]);ax.set_ylim(1.43,-.43)
ax.set_xlim(0,152);ax.set_xticks(range(0,151,30));ax.grid(axis="x",color="#e8edef")
ax.spines[:].set_visible(False);ax.tick_params(length=0,pad=7)
ax.set_xlabel("Seconds saved per run   ·   Higher is faster",labelpad=9)
fig.text(.23,.055,"●  Earlier upstream revision (two pairs)",color="#526e7b",weight="bold",size=9.5)
fig.text(.66,.055,"◆  Updated revision (one pair)",color="#067068",weight="bold",size=9.5)
fig.savefig(root/"test-waits.png",dpi=150)
