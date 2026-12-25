import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from shotlib import *
# one camera move over fifteen players: grimoire, robe, land and light change with every cut, ever faster, and stop on the Hearthbook
SLOTS=[('raindropReader','water','saltstair','saltHerons',6,3),('mudbound','earth','paperwood','thornOwls',6,5),('bellHymnal','sound','chimewick','pennyHares',5,7),('frostPsalter','frost','mirrorwinter','saltHerons',5,9),('kiteAlmanac','storm','kiteReach','lanternMoths',4,8),('moltenLedger','glass','kilnDeep','thornOwls',4,8),
 ('tidepoolTales','water','saltstair','pennyHares',4,4),('thousandFolds','paper','paperwood','lanternMoths',3,6),('windbound','air','kiteReach','saltHerons',3,3),('matchbook','fire','kilnDeep','pennyHares',3,2),('looseLeaf','air','mirrorwinter','thornOwls',3,5),('hollowHive','earth','paperwood','lanternMoths',3,9),('tideAtlas','water','saltstair','saltHerons',3,9),('rootbound','earth','mirrorwinter','thornOwls',3,9),('hearthbook','fire','chimewick','lanternMoths',18,9)]
GLOW=dict(fire='#ff9238',water='#4cc3ff',air='#a5ffe0',earth='#c6e85a',sound='#ffdd66',paper='#fff6de',glass='#ff8cc6',storm='#b894ff',frost='#c8f4ff',ink='#8e75ff')
start=0; names=[]
for i,(b,e,a,c,n,rank) in enumerate(SLOTS):
    last=i==len(SLOTS)-1
    k=[dict(n=0,l=[.75,5.7,-1],o=[196,10.8,-2.0],f=46,r=-9),dict(n=30,l=[.85,5.5,-1],o=[182,9.6,-1.7],f=46,r=3),dict(n=55,l=[1.0,5.4,-1.2],o=[170,8.8,-1.4],f=45,r=9),dict(n=73,l=[1.7,5.3,-2.2],o=[176,3.4,-.5],f=66,r=-12)]
    if last: k=[dict(n=55,l=[1.0,5.4,-1.2],o=[170,8.8,-1.4],f=45,r=9,e='in3'),dict(n=73,l=[1.9,5.2,-2.4],o=[177,3.2,-.3],f=70,r=-14)]
    for q in k: q['n']-=start
    s=dict(area=a,world=a+('_night' if i%2 or last else ''),ring=1+i%7,turn=0,origin=[0,0,0],frames=n,fps=30,lead=.75,t0=0,speed=[[0,.25]] if not last else [[0,.3],[18,1]],
      things=[dict(kind='man',at=[0,0,0],turn=4,rank=rank,clan=c,element=e,play=[[-.62,'call']],wind=[-7,5,15]),
              dict(kind='Grimoires',id=b,at=[1.95,5.15,-2.5],turn=172,tier=2,scale=1.0,play=[[-.45,'open',dict(hit=.2)]] if not last else [[-.3,'basic'],[.12,'burst',dict(hit=.35)]])],
      fx=[dict(id='touch',t=-.06,**{'from':[1.95,5.15,-2.5]},to=[1.95,5.15,-2.5],element=e)] if not last else [],
      extra=dict(embers=[dict(n=90,at=[0,0,0],box=[24,14,24],rise=1.5,size=.3,c=[GLOW[e],'#ffffff',GLOW[e]],b=5,seed=i)],pages=[dict(n=7,at=[-1,8.5,2],box=[18,7,10],size=.7,speed=1,seed=i)],
        lights=[dict(on=2,off=[0,.4,-.8],c=GLOW[e],r=20,power=6,keys=[[0,6],[4,3.2]] if not last else [[0,5],[8,6],[18,22]]),dict(at=[-9,8,6],c=GLOW[e],r=26,power=4),dict(at=[4,6,-9],c='#ffe2c0',r=18,power=.8)]),
      clear=[[0,-1112,80,20]] if a=='kilnDeep' else [],cam=dict(sway=0,keys=k),shutter=.5,shadow=40,dof=[dict(n=0,at=dict(on=1,bone='Head'),power=.55,most=14)])
    save(f'c_{i:02d}',s); names.append(f'c_{i:02d}'); start+=n
print(start,' '.join(names))
