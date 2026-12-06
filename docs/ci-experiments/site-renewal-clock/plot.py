"""Plot the measured section duration and both full-fixture pairs."""
import csv
import json
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

root=Path(__file__).parent
rows=list(csv.DictReader((root/"hosted.csv").open()))
local=json.loads((root/"section-seconds.json").read_text())
measures=[("Renewal section · local",{r["timer"]:r["seconds"] for r in local})]+[
    (f"Full fixture · hosted pair {i+1}",{r["timer"]:int(r["fixture_s"]) for r in rows if r["pair"]==str(i)})
    for i in range(2)]
fig,ax=plt.subplots(figsize=(8,3.8))
fig.subplots_adjust(left=.29,right=.93,top=.75,bottom=.18)
fig.suptitle("One controlled timer tick shortens the CI test", fontsize=17, weight="bold",x=.035,ha="left")
fig.text(.035,.83,"Seconds to complete the same assertions. Lower is faster.",color="#47616b")
for i,(_,group) in enumerate(measures):
    for arm,dy,color in [("wall",-.16,"#748b95"),("controlled",.16,"#11736d")]:
        v=group[arm]
        ax.barh(i+dy,v,.24,color=color)
        ax.text(v+4,i+dy,f"{v:.1f}s" if i==0 else f"{v}s",va="center",size=10)
ax.set_yticks(range(3),[label for label,_ in measures])
ax.set_ylim(2.5,-.5);ax.set_xlim(0,288);ax.set_xticks([])
ax.spines[:].set_visible(False);ax.tick_params(length=0,pad=7)
fig.text(.29,.085,"■  Wall-clock sleep",color="#536d78",weight="bold")
fig.text(.56,.085,"■  Controlled tick",color="#11736d",weight="bold")
fig.savefig(root/"renewal.png",dpi=150)
