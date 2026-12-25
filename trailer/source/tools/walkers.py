"""Four players, one of each clan, side by side in the aura walk. The game's own film mode plays each of them (ingame.luau, mode aura,
place=none, one x each, 44.444 pictures a second = 0.675 of real speed, so that a foot comes down every 24 pictures):
  lune run tools/lune/ingame -- aura /tmp/walk/w1.json clan=saltHerons book=tideAtlas beast=drownlight x=-8.4 rank=8 power=3000000 place=none from=84 fps=44.444444 to=4.4 film
This lays the four into one shot: walkers.py  -> shots/clan.l + clan.head.json, specs/clan.json. Feet come down on pictures 12+PRE and 36+PRE."""
import json,sys; sys.path.insert(0,'/home/claude/trailer/tools')
from shotlib import *
FIRST,PRE,N=92,4,52
W=[json.load(open(f'/tmp/walk/w{i}.json')) for i in(1,2,3,4)]; A=[json.load(open(f'/tmp/walk/n{i}.json')) for i in(1,2,3,4)] # w: with beast, n: beast=none, for the flight past the capes
rows=[];tr=[]
for n in range(N):
    fr=[w['frames'][FIRST-PRE+n] for w in(A if n<PRE+24 else W)]; one={k:v for k,v in fr[0].items() if k!='cam'}; one['fx']=[x for f in fr for x in f['fx']]
    rows.append(json.dumps(one,separators=(',',':'))); z=fr[0]['cam']['l'][2]; tr.append([dict(root=[0,0,z],Head=[0,5,z])])
open(T+'/shots/clan.l','w').write('\n'.join(rows)); json.dump(dict(count=N,fps=30,base=[0,0,0,1,0,0,0,1,0,0,0,1],tracks=tr,times=[n/30 for n in range(N)],env=W[0].get('env')),open(T+'/shots/clan.head.json','w'))
c=c0=PRE+24 # the cut from behind to the front
at=lambda y,z=0:dict(on=1,off=[0,y,z],soft=2)
at2=lambda x,y:dict(on=1,off=[x,y,0],soft=2)
light=lambda x,z,c,p,k:dict(on=1,off=[x,3.4,z],c=c,r=13,power=p,keys=k)
save('clan',dict(area='chimewick',world='chimewick_night',frames=N,shutter=.5,shadow=44,lamps=7,nofolk=True,things=[{}],
  cam=dict(sway=.15,floor=.35,keys=[dict(n=0,p=dict(on=1,off=[-13.4,1.7,7.6],soft=2),l=at2(-9.8,2.9),f=50,r=-6),dict(n=PRE,p=dict(on=1,off=[-11.6,1.8,7.4],soft=2),l=at2(-8.0,2.9),f=50,r=-5),dict(n=PRE+12,p=dict(on=1,off=[-.6,2.0,6.9],soft=2),l=at2(.6,3.0),f=50,r=0),dict(n=c-1,p=dict(on=1,off=[10.6,2.5,6.4],soft=2),l=at2(8.4,3.2),f=50,r=6),
    dict(n=c,l=at(3.0),o=[169,17.4,-2.2],f=42,r=5,cut=True),dict(n=N-1,l=at(3.5),o=[187,14.4,-2.0],f=42,r=-4)],
    shake=[[PRE+12,1.5,2.5,.8],[PRE+36,1.5,2.5,.8]]),
  extra=dict(embers=[dict(n=130,at=[0,3,48],box=[36,14,60],rise=1.6,size=.26,c=['#8fb8ff','#ffb04a','#b0ff9a'],b=4)],
    lights=[light(x,z,c,p,k) for x,c,p in((-8.4,'#6fb8ff',1.6),(-2.8,'#ff9238',1.8),(2.8,'#bfe8ff',1.5),(8.4,'#9ae06a',1.6)) for z,k in((6.5,[[c0-1,1.3],[c0,0]]),(-6,[[c0-1,0],[c0,1]]))])))
print('written',tr[0],tr[-1])
