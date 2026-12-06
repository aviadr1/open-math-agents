"""Render the restart benchmark from push-runs.csv in the same directory."""
import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

here = Path(__file__).parent
with (here / "push-runs.csv").open() as source:
    runs = list(csv.DictReader(source))
markers = [row for row in runs if row["verified_marker_only"] == "1"]
def duration(rows):
    return sum(int(row["job_seconds"]) for row in rows)
def hours(seconds):
    h, m = divmod(round(seconds / 60), 60)
    return f"{h}h {m:02}m"

t, m = duration(runs), duration(markers)
fig = plt.figure(figsize=(10.2, 3.05), facecolor="#ffffff")
ax = fig.add_axes([0, 0, 1, 1], xlim=(0, 1), ylim=(0, 1))
ax.axis("off")
ink, sub = "#152e39", "#41565e"
def label(x, y, value, size, color=ink, weight="normal", align="left"):
    ax.text(x, y, value, ha=align, va="center", color=color, fontsize=size, weight=weight)
label(.035, .855, f"{100*m/t:.1f}% of test runner time went to worker restarts", 21, weight="bold")
label(.035, .705, "100 consecutive upstream push-triggered test runs  •  Dec 3–6, 2026 UTC", 12, sub)
for y, name, frac, left, right in (
    (.44, "Runner time", m/t, hours(m), hours(t-m)),
    (.20, "Test runs", len(markers)/len(runs), str(len(markers)), str(len(runs)-len(markers)))):
    label(.035, y, name, 12, weight="bold")
    x, width = .20, .765
    for start, span, color, value, textcolor in (
        (x, width*frac, "#a43f16", left+"  restart only", "white"),
        (x+width*frac, width*(1-frac), "#e3eaec", right+"  other pushes", ink)):
        ax.add_patch(Rectangle((start, y-.082), span, .164, facecolor=color, edgecolor="none"))
        label(start+span/2, y, value, 12, textcolor, "bold", "center")
fig.savefig(here/"restart-benchmark.png", dpi=150, facecolor="white")
