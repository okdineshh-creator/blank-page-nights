import json,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
D=['deadweight','halfpast','strikethrough','quillflock','bottomwell','rimejaw','snuffwick','blockquote','proofglare','lastword']
import os
def one(id):
    p=dict(source='forge',luck='none',bright=False,short=True,forge='quick',device='desktop',size=[1920,1080],fps=30,hold=.5,errors=[0,0,0],pump=.2,taps=.3,items=[dict(kind='beast',id=id,rank='DEVIL',isNew=True,star=0)],sounds=f'/home/claude/trailer/shots/eyes/{id}.txt',to=14)
    p['from']=0
    if not os.path.exists(f'/home/claude/bpn16/src/shared/Looks/Beasts/{id}.luau'): p['like']=[id,'naberius',id.capitalize(),'The Devil','earth']
    f=f'/home/claude/trailer/shots/eyes/{id}.plan.json'; json.dump(p,open(f,'w'))
    r=subprocess.run(['lune','run','tools/library/play','--',f,f'/home/claude/trailer/shots/eyes/{id}.scene.json'],cwd='/home/claude/bpn16',capture_output=True,text=True)
    return id,(r.stdout+r.stderr).strip().split('\n')[-1][:300]
with ThreadPoolExecutor(3) as ex:
    for a in ex.map(one,sys.argv[1:] or D): print(*a)
