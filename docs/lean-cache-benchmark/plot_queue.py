"""Plot the measured CI-esta percentiles; rows have their own population."""
import json
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

here=Path(__file__).parent
group=json.loads((here/'upstream-queue.json').read_text())['groups'][0]
fig,ax=plt.subplots(figsize=(8,3.8))
fig.subplots_adjust(left=.30,right=.92,bottom=.18,top=.76)
fig.suptitle("Where a proof check spends its time",x=.06,ha='left',fontsize=20,weight='bold',color='#173642')
fig.text(.06,.815,'50 completed upstream workflows sampled by CI-esta  ·  Dec 6, 2026',color='#425a64',fontsize=11)
kinds=[('Job queue','queue_s'),('Core cache restore','cache_s'),('Compile and audit','work_s'),('Workflow to check result','verdict_s')]
for i,(name,key) in enumerate(kinds):
    row=group[key]
    ax.plot([row['median_s'],row['p95_s']],[i,i],color='#a7c7cc',lw=3)
    ax.scatter(row['p95_s'],i,color='white',edgecolor='#007779',s=50,zorder=3,label='95th percentile' if i==0 else '')
    ax.scatter(row['median_s'],i,color='#007779',s=38,zorder=4,label='Median' if i==0 else '')
    ax.text(row['p95_s']+4,i,f"{int(row['median_s'])} / {int(row['p95_s'])} s",va='center',fontsize=9)
ax.set_yticks(range(4),[f'{name} (n={group[key]["n"]})' for name,key in kinds])
ax.set_ylim(3.55,-.55); ax.set_xlim(0,160);ax.set_xticks([0,30,60,90,120],['0','30','60','90','120 s'])
ax.spines[:].set_visible(False);ax.grid(axis='x',alpha=.15);ax.tick_params(length=0)
fig.text(.06,.045,'Dots show median and 95th percentile. Each statistic uses jobs with that timing.',fontsize=9,color='#425a64')
fig.savefig(here/'upstream-queue.png',dpi=150)
