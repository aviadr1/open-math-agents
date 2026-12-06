"""Generate the hosted before/after chart from the four paired full fixtures."""
from pathlib import Path
import csv
from statistics import mean

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

root=Path(__file__).parent
trials=[("Batch PR integration test", "batch-hosted.csv", "stamp", "shared","isolated"),
        ("Site batch integration test", "site-hosted.csv", "timer", "wall","controlled")]
fig,ax=plt.subplots(figsize=(8,3.35))
fig.subplots_adjust(left=.30,right=.90,top=.69,bottom=.21)
fig.suptitle("Faster tests on pushes that still need CI",x=.035,ha="left",weight="bold",size=17)
fig.text(.035,.78,"Mean seconds for each complete integration test on GitHub-hosted runners · two pairs each",size=9.8,color="#49606d")
for i,(_,filename,key,before,after) in enumerate(trials):
    records=list(csv.DictReader((root/filename).open()))
    for dy,arm,color in [(-.18,before,"#798e98"),(.18,after,"#096f67")]:
        value=mean(int(row["fixture_s"]) for row in records if row[key]==arm)
        ax.barh(i+dy,value,.30,color=color)
        ax.text(value+4,i+dy,f"{value:g} s",va="center",size=11,weight="bold")
ax.set_ylim(1.48,-.48);ax.set_xlim(0,290);ax.set_xticks([])
ax.set_yticks(range(2),[t[0] for t in trials]);ax.tick_params(length=0,pad=7);ax.spines[:].set_visible(False)
fig.text(.30,.075,"■  Before",weight="bold",color="#536d78")
fig.text(.56,.075,"■  After",weight="bold",color="#096f67")
fig.savefig(root/"test-waits.png",dpi=150)
