"""Plot the measured population and restart-only replay. Uses Matplotlib."""
import csv
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

root=Path(__file__).parent
def read(name):
    with (root/name).open() as stream:
        return list(csv.DictReader(stream))

prs=read('prs.csv')
pushes=read('pushes.csv')
before=sum(int(r['runner_s']) for r in pushes)/3600
freed=sum(int(r['runner_s']) for r in pushes if r['skip']=='1')/3600
fig,(left,right)=plt.subplots(1,2,figsize=(10.2,3.8),layout='constrained',gridspec_kw={'width_ratios':[1.15,1]})
fig.suptitle('Where merging #209732 would change CI',weight='bold',size=16)
left.set_title(f'Last {len(prs)} upstream PRs',loc='left')
labels=['Individual submissions','Batch submissions','Other PRs']
counts=[sum(int(r[col]) for r in prs) for col in ('individual_proof_route','batch','test_suite')]
for i,(label,n,color) in enumerate(zip(labels,counts,['#aebac5','#116d68','#a57b2f'])):
    left.barh(i,n,color=color);left.text(n+6,i,str(n),va='center',fontsize=10)
left.set_yticks(range(3),labels);left.set_xlim(0,510);left.invert_yaxis();left.set_xlabel('PRs')
right.set_title('100 completed main-push test runs',loc='left')
right.barh(0,before-freed,color='#95a7b6')
right.barh(0,freed,left=before-freed,color='#16736d')
right.barh(1,before-freed,color='#95a7b6')
right.text(before-freed+freed/2,0,f'{freed:.1f} h\nskipped',ha='center',va='center',color='white',weight='bold')
for i,n in enumerate([before,before-freed]):
    right.text(n+.3,i,f'{n:.1f} h',va='center')
right.set_yticks([0,1],['Observed','Marker filter¹']);right.invert_yaxis();right.set_xlim(0,before*1.22);right.set_xlabel('Occupied runner-hours')
for ax in (left,right):
    ax.spines[['right','left','top']].set_visible(False);ax.grid(axis='x',alpha=.14);ax.set_axisbelow(True);ax.tick_params(length=0)
fig.text(.01,-.05,'¹ Replay removes only verified restart-only pushes and holds all other job times fixed.',size=9,color='#384b5c')
fig.savefig(root/'impact.png',dpi=150,bbox_inches='tight')
