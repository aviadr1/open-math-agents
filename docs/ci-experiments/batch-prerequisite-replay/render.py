"""Plot the measured paired speed changes on the three replicated workloads."""
from pathlib import Path
import json
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter

root=Path(__file__).parent
trials=[('coldsource','Cold checkout on demand\nFour serial checks','eager','lazy'),
        ('pinned','Compiled Erdős prefix\nFour serial checks','cold','warm'),
        ('three','Build sibling seed in worker\nThree proofs, three lanes','cold','warm')]
if (root/'delivered/trials.json').is_file():
    trials.append(('delivered','Restore prebuilt sibling seed\nThree proofs, three lanes','cold','warm'))
groups=[]
for directory,label,base,trial in trials:
    raw=json.loads((root/directory/'trials.json').read_text())
    by={(r['pair'],r['arm']):r['total_s'] for r in raw}
    groups.append([100*(1-by[n,trial]/by[n,base]) for n in sorted({r['pair'] for r in raw if r['arm'] in (base,trial)})])
values=sum(groups,[])
lo,hi=min(-5,min(values)),max(5,max(values))
fig,ax=plt.subplots(figsize=(9,1.1 + .95*len(trials)))
fig.subplots_adjust(left=.32,right=.91,bottom=.2,top=.75)
fig.suptitle('How much sooner did the group finish?',x=.045,y=.97,ha='left',size=18,weight='bold')
fig.text(.045,.828,'Each dot compares two fresh hosted runners. Right of zero means the candidate finished sooner.',color='#49606d',size=10)
ax.axvline(0,color='#374750',lw=1.2)
for i,points in enumerate(groups):
    for j,value in enumerate(points):
        color='#08796e' if value>=0 else '#aa4f34'
        y=i+(j-1)*.23
        ax.scatter(value,y,s=47,color=color,zorder=3)
        ax.annotate(f'{value:+.1f}%',(value,y),xytext=(7,0),textcoords='offset points',va='center',color=color,size=9)
ax.set_xlim(lo-6,hi+13);ax.set_ylim(len(trials)-.5,-.5)
ax.set_yticks(range(len(trials)),[t[1] for t in trials],fontsize=10)
ax.xaxis.set_major_formatter(FuncFormatter(lambda x,_:f'{x:g}%'))
ax.set_xlabel('Elapsed time saved relative to the control',labelpad=7)
ax.grid(axis='x',color='#e3ebec');ax.set_axisbelow(True)
ax.spines[:].set_visible(False);ax.tick_params(length=0,pad=6)
fig.savefig(root/'verdict-time.png',dpi=155)
