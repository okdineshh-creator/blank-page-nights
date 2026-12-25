# Writes the plans of the trailer's shots: every function gives back a spec for director.luau, cams.mjs and film.cjs
import json, math, random
T='/home/claude/trailer'
HIT=dict(emberhound=.75,duskwyrm=2.2,hollowstag=1.8,archdrake=2.0,colossus=2.0,drownlight=1.8,shardtail=1.6,hellmaw=1.6,veilstalker=1.6,cairnhorn=1.6,gatewarden=2.0,hivecrown=2.2)
FOES=dict(chimewick=['ringer','belfryGuard'],paperwood=['snipper','boxKnight'],kilnDeep=['stoker','furnaceGuard'],saltstair=['deckhand','diverGuard'],kiteReach=['windRunner','millGuard'],mirrorwinter=['snowFencer','glacierGuard'])
def save(name,s):
    json.dump(s,open(f'{T}/specs/{name}.json','w')); return s
def foes(area,at,n=8,spread=9,seed=1,face=(0,0),hit=None,scale=1,colour=None,kinds=None,fly=1):
    r=random.Random(seed); out=[]
    for k in range(n):
        a=k/n*2*math.pi+r.random()*.5; q=spread*(.45+.55*r.random()); x,z=at[0]+math.cos(a)*q,at[2]+math.sin(a)*q*.8
        turn=math.degrees(math.atan2(-(face[0]-x),-(face[1]-z)))
        t=dict(kind='Knights',id=(kinds or FOES[area])[k%len(kinds or FOES[area])],at=[round(x,2),0,round(z,2)],turn=round(turn,1),scale=scale,detail=2)
        if hit is not None:
            d=math.hypot(x-at[0],z-at[2]) or 1
            t['act']=[[round(hit+.03*r.random(),3),'launch',[round((x-at[0])/d+.2*(r.random()-.5),2),.6,round((z-at[2])/d-.4,2)],round((5+7*r.random())*fly,1),round(.9+.5*r.random(),2),3,r.choice([1,2,-1])]]
        out.append(t)
    return out
def ult(beast,book,element,area='chimewick',clan='lanternMoths',frames=126,t0=0.05,speed=None,ring=1,back=22,**k):
    h=HIT[beast]
    things=[dict(kind='man',at=[0,0,0],turn=0,rank=9,clan=clan,element=element,play=[[0,'cast']]),
            dict(kind='Grimoires',id=book,at=[-2.4,3.4,-1],turn=28,tier=2,play=[[0,'open',dict(hit=.14)]]),
            dict(kind='Beasts',id=beast,at=[5.5,0,3.5],big=True)]
    things+=foes(area,(0,0,-26),8,9,3,hit=h)
    s=dict(area=area,ring=ring,turn=0,origin=[0,0,back],frames=frames,fps=30,lead=1.0,t0=t0,stage=True,screen=True,speed=speed or [[0,1]],things=things,
        look=dict(p=[6,9,15],l=[0,4,-8],f=50),
        fx=[dict(id=beast+'.ultimate',t=0,stage=True,owner=3,book=2,root=[0,0,0],to=[0,0,-26],hits=[t['at'] for t in things[3:]],hit=h,arena=48)],
        cam=dict(game=dict(cut=9)),shadow=80)
    s.update(k); return s

ELEM=dict(chimewick='sound',paperwood='paper',kilnDeep='glass',saltstair='water',kiteReach='storm',mirrorwinter='frost')
CLANS=['lanternMoths','saltHerons','pennyHares','thornOwls']
STATUE=[[0,-1112,80,20]]
def fly(area,i,frames=18,light=None):
    "through a land from one barrier to the next: a breath to see it, then full speed, and the barrier bursts in front of the camera"
    way=1 if i%2 else -1; th=foes(area,(0,0,-8),8,15,i+4,face=(0,40)); B=frames-7
    for k,t in enumerate(th): # they are thrown as the camera shoots past
        z=t['at'][2]; when=(frames*.45+(12-z)/64*frames*.5)/30-.05
        t['act']=[[round(max(.02,when),3),'launch',[1 if t['at'][0]>0 else -1,.8,-.6],9,1.1,3,2]]
    s=dict(area=area,ring=2,turn=0,origin=[0,0,0],frames=frames,fps=30,lead=.6,t0=0,speed=[[0,1]],things=th,
        fx=[dict(id='barrierBreak',t=round(B/30,3),root=[0,0,-55,180],to=[0,8,-55],element=ELEM[area],big=True)],
        walls={'2':B,'3':999},
        cam=dict(keys=[dict(n=-1,p=[-way*9,13,57],l=[way*3,10,-30],f=74,r=way*26),dict(n=frames*.45,p=[way*8,6.5,16],l=[-way*3,10,-55],f=84,r=-way*20),dict(n=frames*.75,p=[way*2,8,-22],l=[0,12,-90],f=92,r=way*12),dict(n=frames,p=[0,11,-53],l=[0,12,-130],f=98,r=way*44)],floor=2),
        shutter=.4,shadow=90,lamps=5)
    if area=='kilnDeep': s['clear']=STATUE
    if light: s['world']=f'{area}_{light}'
    return s
def boss(area,id,n,clip_t0,warn,frames,cam,at=(0,0,-15),path=None,scale=1.0,speed=None,man=(3,0,7),element='fire',clan='lanternMoths',fxid=None,light=None,to=None,extra=None,ring=8,manplay=None,**k):
    "a boss strikes: the clip starts so that the blow lands at story time 0"
    th=[dict(kind='man',at=list(man),turn=8,rank=8,clan=clan,element=element,play=manplay or [[-.2,'cast']],wind=[4,3,12]),
        dict(kind='Bosses',id=id,at=list(at),turn=180,scale=scale,play=[[-warn,f'attack{n}',dict(hit=warn)]],watch=list(man))]
    if path: th[1]['path']=path
    s=dict(area=area,ring=ring,turn=0,origin=[0,0,0],frames=frames,fps=30,lead=max(.6,warn+clip_t0+.2) if False else warn+.4,t0=clip_t0,speed=speed or [[0,1]],things=th,
        fx=[dict(id=fxid or f'{id}.x',t=-warn,hit=warn,**{'from':list(at)},to=list(to or man),owner=2,enemy=True)] if fxid else [],
        cam=cam,shutter=.45,shadow=70)
    if area=='kilnDeep': s['clear']=STATUE
    if extra: s['extra']=extra
    if light: s['world']=f'{area}_{light}'
    s.update(k); return s

BOOK=dict(fire='hearthbook',water='tideAtlas',air='looseLeaf',earth='rootbound',sound='bellHymnal',paper='thousandFolds',glass='moltenLedger',storm='kiteAlmanac',frost='frostPsalter',ink='kiteAlmanac')
def spell(area,element,which,frames,cam,t0=-.12,hit=.6,to=(0,0,-22),clan='lanternMoths',light=None,ring=3,n=8,spread=9,fly=1.4,spots=None,rank=7,speed=None,man=None,manclip=None,extra=None,seed=5,**k):
    th=[man or dict(kind='man',at=[0,0,0],turn=0,rank=rank,clan=clan,element=element,play=manclip or [[0,'cast']],wind=[3,4,14]),
        dict(kind='Grimoires',id=BOOK[element],at=[-2.2,3.7,-1.2],turn=24,tier=2,play=[[0,which if which!='basic' else 'basic',dict(hit=hit)]])]
    f=foes(area,to,n,spread,seed,hit=hit,fly=fly); th+=f
    s=dict(area=area,ring=ring,turn=0,origin=[0,0,0],frames=frames,fps=30,lead=.8,t0=t0,speed=speed or [[0,1]],things=th,
        fx=[dict(id=f'{element}.{which}',t=0,**{'from':[-2.2,3.7,-1.6]},to=list(to),hit=hit,owner=2,hits=[t['at'] for t in f],arena=40)],cam=cam,shutter=.6,shadow=70)
    if spots: s['fx'][0]['spots']=spots
    if light: s['world']=f'{area}_{light}'
    if extra: s['extra']=extra
    s.update(k); return s
