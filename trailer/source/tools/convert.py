# turns a scene file of the game's own film tools into a shot of mine: convert.py scene.json name first last  (tracks: 1 = where the cut's camera looks)
import json,sys
src,name,a,b,dz,dy=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),float(sys.argv[5]),float(sys.argv[6])
s=json.load(open(src)); fr=s['frames'][a:b]; T='/home/claude/trailer/shots/'
print(len(s['frames']),{k:(v if not isinstance(v,(list,dict)) else type(v).__name__) for k,v in s.items()}.keys(), list(fr[0].keys()), fr[0].get('cam'))
open(T+name+'.l','w').write('\n'.join(json.dumps({k:v for k,v in f.items() if k!='cam'},separators=(',',':')) for f in fr))
tr=[[{'root':[f['cam']['l'][0],0,f['cam']['l'][2]+dz],'Head':[f['cam']['l'][0],5,f['cam']['l'][2]+dz]}] for f in fr]
json.dump(dict(count=len(fr),fps=30,base=[0,0,0,1,0,0,0,1,0,0,0,1],tracks=tr,times=[i/30 for i in range(len(fr))],env=s.get('env')),open(T+name+'.head.json','w'))
print('from',tr[0][0]['root'],'to',tr[-1][0]['root'])
