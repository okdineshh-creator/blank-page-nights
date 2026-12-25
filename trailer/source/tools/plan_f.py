import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from shotlib import *
STATUE=[[0,-1112,80,20]]
K=lambda *k,**o: dict(keys=list(k),sway=.4,**o)
# ---- the end of the hook: the bell lands on an empty place, the wyrm breaks it
hook=json.load(open(T+'/specs/hook.json'))
bell=dict(kind='Bosses',id='crackbell',at=[0,0,0],turn=180,scale=1.45,play=[[-1.6,'attack1',dict(hit=1.6)],[.78,'stagger'],[1.62,'fall']],
  path=[[-1.4,-1,7,-30,180],[-.54,1,6,-26,180],[-.40,1,4.5,-15,180],[-.25,.6,1.6,-7,180],[-.12,.3,0,-2.8,180],[0,0,0,-.8,180],[.78,0,0,-.8,180],[1.0,.5,0,-6,186],[1.6,.5,0,-7,184],[2.0,1,0,-13,180]],
  act=[[.80,'flash','B894FF'],[.80,'freeze',.09,1],[1.62,'flash','FFFFFF'],[1.62,'freeze',.12,1]])
wyrm=dict(kind='Beasts',id='duskwyrm',at=[-3,-1,16],turn=0,scale=1.5,big=True,play=[[-2.05,'special'],[.12,'attack',dict(hit=.68)],[.92,'special',dict(hit=.7)]],watch=[0,6,-6],
  path=[[-.6,-3.2,-1.2,17,4],[.1,-3.4,-1.2,16,2],[.5,-2,2.5,15,2],[.8,-1,0,11,0],[1.1,-1,1,13,0],[1.62,0,1.5,9,0],[2.6,0,0,10,0]])
man=dict(kind='man',at=[0,0,0],turn=6,rank=9,clan='lanternMoths',element='fire',play=[[-1.0,'call'],[.62,'cast'],[1.45,'call']],wind=[-6,5,16],
  path=[[-.5,0,0,0,6,0,0],[-.10,0,0,0,6,0,0],[.12,-7,2.6,-7,-60,-10,-40,'out'],[.34,-10.5,0,-10.5,-150,0,0,'in'],[3,-10.5,0,-10.5,-150,0,0]])
book=dict(kind='Grimoires',id='hearthbook',at=[2.7,5,-1.9],turn=176,tier=2,scale=.85,play=[[-.75,'basic'],[.6,'skill1'],[1.4,'burst']],path=[[-.2,2.7,5,-1.9,176],[.15,-5,6,-8,120],[.36,-8.2,4.4,-9.6,40],[3,-8.2,4.6,-9.6,40]])
F=78
s=dict(area='chimewick',ring=1,turn=0,origin=[0,0,4],frames=F,fps=30,lead=2.2,t0=-.10,speed=[[0,.55],[4,1],[22,1],[26,.25],[34,.9],[48,1],[50,.3],[58,.55],[F,1]],things=[man,book,wyrm,bell],
  fx=[dict(id='crackbell.drop',t=-1.35,**{'from':[0,0,-18]},to=[0,0,0],enemy=True,owner=4,hit=1.35),
      dict(id='duskwyrm.wild1',t=.12,hit=.68,to=[0,4,-1],owner=3,hits=[[0,6,-1]]),dict(id='bigHit',t=.80,to=[0,8,0],element='storm',size=2.2,hits=[[0,8,0]],power=2),
      dict(id='fire.burst',t=1.18,hit=.44,**{'from':[-8.2,4.4,-9.6]},to=[0,4,-6],owner=2,hits=[[0,6,-6]]),
      dict(id='bossBreak',t=1.30,hit=.32,root=[0,0,-7,180],to=[0,6,-7],owner=4,big=True)],
  numbers=[[.80,1412000,1,17,-2,True],[1.62,9840000,0,18,-8,True]],
  hide=[dict(c='#f8aa43',k='box')],env={},
  extra=dict(embers=hook['extra']['embers'],pages=hook['extra']['pages'],lights=[dict(on=2,off=[0,.4,-1.2],c='#ff9238',r=26,power=6),dict(at=[-14,14,2],c='#ffb35c',r=46,power=5)]),
  cam=dict(sway=.3,keys=[dict(n=0,l=[-1.5,7,-1],o=[206,24,-5],f=64,r=9),dict(n=8,l=[-4,6,-4],o=[214,21,-4.5],f=66,r=-6),dict(n=22,l=[-5,6.5,-6],o=[226,19,-5],f=60,r=-12),
     dict(n=23,l=[0,11,2],o=[262,30,-9],f=52,r=12,cut=True),dict(n=34,l=[0,9,-2],o=[246,26,-7],f=58,r=2),dict(n=47,l=[0,9,-3],o=[232,28,-6],f=58,r=-6),
     dict(n=48,l=[0,9,-4],o=[168,31,-6.5],f=60,r=-12,cut=True),dict(n=58,l=[0,10,-6],o=[180,30,-7],f=62,r=2),dict(n=F,l=[0,9,-8],o=[196,38,-5],f=66,r=8)],shake=[[3,5,7,1.1],[26,3.5,7,1],[50,5,9,1]]),shutter=.6,shadow=70)
save('payoff',s)
# ---- the speed run: the camera chases the runner, wall after wall bursts in front of him
def runner(area,clan,elem,frames=48,light=None,beast='emberhound'):
    v=165.0; L=frames/30; z0=10.0
    path=[[-1,0,0,z0+v,0],[L+1,0,0,z0-v*(L+1),0]]
    th=[dict(kind='man',at=[0,0,z0],turn=0,rank=9,clan=clan,element=elem,play=[[-.9,'run',dict(loop=True)]],path=path,wind=[0,4,30]),
        dict(kind='Beasts',id=beast,at=[5,0,z0],turn=0,big=True,scale=1.15,play=[[-.9,'run',dict(loop=True)]],path=[[-1,8,0,z0-6+v,0],[L+1,8,0,z0-6-v*(L+1),0]])]
    fx=[]; w={}
    for k,z in ((2,-55),(3,-170),(4,-285)):
        t=(z0-z-26)/v; w[str(k)]=round(t*30); fx.append(dict(id='barrierBreak',t=round(t,3),root=[0,0,z,180],to=[0,8,z],element=['sound','storm','frost'][k-2],big=True))
    for c in ((0,0,-5),(0,0,-115),(0,0,-230)):
        f=foes(area,c,10,15,int(-c[2])+9,face=(0,c[2]+40))
        for q in f:
            when=(z0-q['at'][2]-7)/v; q['act']=[[round(max(.02,when),3),'launch',[1.5 if q['at'][0]>0 else -1.5,1.0,-1.1],11,1.1,3,2]]
            if abs(q['at'][0])<4: q['at'][0]=4.5 if q['at'][0]>=0 else -4.5
            if k%1==0: fx.append(dict(id='hit',t=round(max(.02,when),3),to=[q['at'][0],3,q['at'][2]],element=elem,hits=[[q['at'][0],3,q['at'][2]]]))
        th+=f
    s=dict(area=area,ring=2,turn=0,origin=[0,0,0],frames=frames,fps=30,lead=.9,t0=0,speed=[[0,1]],things=th,fx=fx,walls=w,
      cam=dict(sway=.5,floor=1,keys=[dict(n=0,l=dict(on=1,off=[1,4.5,-14],soft=0),o=[14,30,-2.6],f=70,r=-10),dict(n=12,l=dict(on=1,off=[1.5,5,-14],soft=0),o=[-16,27,-1.6],f=78,r=12),dict(n=26,l=dict(on=1,off=[1,5,-14],soft=0),o=[20,26,-2.4],f=84,r=-14),dict(n=38,l=dict(on=1,off=[0,6,-16],soft=0),o=[-8,27,-1],f=90,r=10),dict(n=frames,l=dict(on=1,off=[0,7,-20],soft=0),o=[0,24,1],f=102,r=-20)],shake=[[w['2'],2.5,6,1.1],[w['3'],2.5,6,1.1],[w['4'],3,6,1.1]]),shutter=.35,subject=1,shadow=80,lamps=5)
    if light: s['world']=f'{area}_{light}'
    return s
save('run',runner('kiteReach','saltHerons','storm',48,None))
# ---- bosses, second try
save('b_kilnjaw',boss('kilnDeep','kilnjaw',2,-.75,1.2,30,K(dict(n=0,l=[0,8.5,-13],o=[26,19,-6],f=52,r=8),dict(n=20,l=[0,8,-9],o=[12,14,-6],f=60,r=-4),dict(n=30,l=[0,8,-7],o=[5,11,-6],f=84,r=-12),shake=[[22,3,8,1]]),fxid=None,path=[[-1.2,0,0,-20,180],[-.35,0,0,-17,180],[0,0,0,-10,180],[.4,0,0,-9,180]],clear=STATUE))
save('b_tide',boss('saltstair','tidewright',1,-.7,1.1,30,K(dict(n=0,l=[0,10,-14],o=[30,20,-8],f=54,r=8),dict(n=20,l=[0,8,-10],o=[12,15,-6],f=62,r=-6),dict(n=30,l=[0,6,-6],o=[4,11,-4],f=78,r=-16),shake=[[21,3,8,1]]),fxid='tidewright.anchor',light='night',element='water',clan='saltHerons'))
save('b_duke',boss('kiteReach','kiteDuke',3,-.85,1.5,30,K(dict(n=0,l=[0,10,-14],o=[-28,22,-7],f=54,r=12),dict(n=14,l=[0,20,-9],o=[-16,22,-17],f=66,r=-2),dict(n=25,l=[0,8,-3],o=[-2,19,-6],f=66,r=-8),dict(n=30,l=[0,6,-3],o=[4,20,-4],f=74,r=-14),shake=[[25,4,8,1]]),fxid='kiteDuke.dive',element='storm',to=[0,0,0],man=[-6,0,8],path=[[-1.5,0,0,-16,180],[-.72,0,0,-16,180],[-.36,0,24,-12,180,0,0,'out'],[-.2,0,25,-9,180],[0,0,0,-1,180,0,0,'in'],[1,0,0,-1,180]]))
save('b_frost',boss('mirrorwinter','ladyFrostpane',4,-.7,1.1,30,K(dict(n=0,l=[0,11,-14],o=[26,17,-9],f=52,r=-8),dict(n=20,l=[0,10,-13],o=[2,13,-8],f=58,r=3),dict(n=30,l=[0,9,-12],o=[-14,10,-7],f=72,r=12),shake=[[21,2.5,8,1]]),fxid='ladyFrostpane.break',light='night',element='frost',clan='saltHerons'))
save('b_crease',boss('paperwood','grandmotherCrease',3,-.75,1.2,30,K(dict(n=0,l=[0,10,-14],o=[-34,18,-7],f=52,r=10),dict(n=20,l=[0,11,-12],o=[-8,14,-8],f=58,r=-4),dict(n=30,l=[0,12,-10],o=[8,11,-8],f=74,r=-14),shake=[[22,3,8,1]]),fxid='grandmotherCrease.unfold',element='fire',clan='thornOwls'))
