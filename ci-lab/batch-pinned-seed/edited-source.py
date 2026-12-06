"""Refuse stale warm proof artifacts after a controlled trusted-source change."""
import os, subprocess, sys
from pathlib import Path
w=Path(os.environ['WS']); scratch=Path(os.environ['RUNNER_TEMP'])
name='reductions/Erdos1052.erdos_1052.R1.lean'
def git(*args, data=None, env=None):
    return subprocess.check_output(['git','-C',str(w),*args],input=data,env=env).strip()
index=dict(os.environ,GIT_INDEX_FILE=str(scratch/'edited.index'))
head=git('rev-parse','HEAD');text=git('show','HEAD:'+name)
blob=git('hash-object','-w','--stdin',data=text+b'\n\nexample : False := True.intro\n')
git('read-tree',head,env=index)
git('update-index','--cacheinfo','100644',blob,name,env=index)
tree=git('write-tree',env=index)
commit=git('commit-tree',tree,'-p',head,'-m','Controlled edit to a trusted prerequisite')
git('checkout','-q','--detach',commit)
# Decouple the compiled-seed invalidation test from sparse-checkout refresh.
git('--literal-pathspecs','restore','--ignore-skip-worktree-bits','--source=HEAD','--worktree','--',name)
assert (w/name).read_bytes().strip().endswith(b'example : False := True.intro')
