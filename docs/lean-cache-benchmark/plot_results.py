"""Plot paired changes in whole-job time from the three timing CSVs."""
import csv
from pathlib import Path
from statistics import median

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import MaxNLocator

root = Path(__file__).parent
trials = [
    ("Small proof (2.3 kB)\nCompressed image", "single"),
    ("Larger proof (232 kB)\nCompressed image", "heavy"),
    ("Three checks + preflight\nCompressed image", "mixed"),
    ("Small proof (2.3 kB)\nUncompressed image", "raw"),
]
fig, ax = plt.subplots(figsize=(9.4, 4.4))
fig.subplots_adjust(left=.30, right=.95, top=.75, bottom=.23)
fig.suptitle("How many seconds did the cache image save?", x=.04, ha="left",
             size=19, weight="bold", color="#16333e")
fig.text(.04,.83,"Restore start through the final checker step. Each dot is one pair of hosted runners.",
         color="#45606c", size=11)
ax.axvline(0, color="#5e727c", linewidth=1.2)
for y, (_, name) in enumerate(trials):
    with (root / f"{name}.csv").open() as stream:
        pairs = {}
        for row in csv.DictReader(stream):
            pairs.setdefault(row["pair"], {})[row["arm"]] = int(row["setup_through_checks_seconds"])
    diffs = sorted(pair["tree"] - pair["image"] for pair in pairs.values())
    ax.plot([min(diffs),max(diffs)], [y,y], color="#b4c3c6", lw=1.2)
    for i, delta in enumerate(diffs):
        # Offset equal or nearly equal observations to make all trials visible.
        dy = .10 if i % 2 else -.10
        ax.scatter(delta,y+dy,s=64,color="#11736d" if delta>0 else "#b74b26",
                   edgecolors="white",linewidth=.7,zorder=3)
    ax.scatter(median(diffs),y,s=28,color="#24333c",marker="D",zorder=4)
ax.set_yticks(range(len(trials)),[entry[0] for entry in trials])
ax.set_ylim(len(trials)-.48,-.48)
ax.xaxis.set_major_locator(MaxNLocator(integer=True, nbins=9))
ax.set_xlabel("Seconds saved through checking     (negative = slower, positive = faster)", labelpad=9)
ax.spines[:].set_visible(False)
ax.tick_params(length=0,pad=7)
ax.grid(axis="x",color="#ecf1f3",zorder=-1)
fig.text(.04,.025,"◆  Median within-pair change. Each workload has its own directory-cache control.",
         size=9,color="#45606c")
fig.savefig(root/"cache-benchmark.png",dpi=150)
