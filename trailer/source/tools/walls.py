# cuts the standing barriers out of a land, so that a shot can let them stand and burst: walls/<area>.json = [{z, pieces}]
import json,os
W='/home/claude/bpn16/out/world/'; K=['box','ball','cyl','wedge','corner']
os.makedirs('/home/claude/trailer/walls',exist_ok=True)
for area in 'chimewick paperwood kilnDeep saltstair kiteReach mirrorwinter'.split():
    a=json.load(open(W+area+'_wall.json')); b=set(map(json.dumps,json.load(open(W+area+'.json'))['shapes']))
    d=[s for s in a['shapes'] if json.dumps(s) not in b]; at=[15]+[-115-115*i for i in range(8)]+[-916]
    out=[{'z':z,'x':0,'pieces':[]} for z in at]
    for s in d:
        k=min(range(len(at)),key=lambda i:abs(at[i]-s[10]))
        if abs(at[k]-s[10])<14: out[k]['pieces'].append(dict(k=K[s[0]],m=s[1],a=round(s[2],3),c=s[3],s=[round(v,3) for v in s[5:8]],p=[round(v,3) for v in s[8:11]]+[round(v,4) for v in s[11:20]]))
    json.dump(out,open(f'/home/claude/trailer/walls/{area}.json','w'))
    print(area,len(d),[(o['z'],len(o['pieces'])) for o in out], max(s[9]+s[6]/2 for s in d))
