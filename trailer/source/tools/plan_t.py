# the training hill of version 16 (needs the newer working copy bpn17): a player who has trained for minutes strikes the bell
import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from shotlib import *
FREE=dict(zip((18,-18,46,-46),('post','bell','flock','golem'))); PAID=dict(zip((57,32,-32,-57),(('robux10','iron'),('robux20','silver'),('robux30','ruby'),('premium','golden'))))
me=-18; th=[dict(kind='man',at=[0,.34,0],turn=0,rank=8,clan='lanternMoths',element='fire',play=[[-.55,'cast'],[.13,'cast'],[.62,'cast']],wind=[2,5,6]),
    dict(kind='Grimoires',id='hearthbook',at=[-2.6,3.9,-1.2],turn=24,tier=3,play=[[-.9,'open',dict(hit=.14)]]),
    dict(kind='Beasts',id='emberhound',at=[-5.6,0,1.4],turn=0,play=[[-.4,'attack1'],[.25,'attack1']],watch=[0,3,-8])]
for lx,t in FREE.items(): th+=[dict(kind='Pad',id='free',at=[me-lx,0,-8],turn=180),dict(kind='Targets',id=t,at=[me-lx,.36,-8],turn=180,detail=3 if lx==me else 2,play=[[-.02,'hit'],[.31,'hit'],[.8,'hit']] if lx==me else [])]
for lx,(k,t) in PAID.items(): th+=[dict(kind='Pad',id=k,at=[me-lx,7,-30],turn=180),dict(kind='Targets',id=t,at=[me-lx,7.9,-30],turn=180,detail=2)]
save('train',dict(world='hill',origin=[121,7,102],turn=-90,frames=36,fps=30,lead=1.2,t0=0,speed=[[0,.7],[10,.35,'smooth'],[36,.6,'smooth']],things=th,
  fx=[],numbers=[],grind=dict(at=[0,.34,0],step=1,t=70,element='fire',beats=[-.55,0,.55],bursts=[[-.45,[0,5.4,-6.8],[0,4,0],3],[.02,[0,5.4,-6.8],[-2,5,2],5],[.33,[0,5.4,-6.8],[0,5,0],4]]),
  cam=dict(sway=.3,keys=[dict(n=0,p=[4.6,1.7,8.2],l=[.8,5.6,-8],f=62,r=-8),dict(n=12,p=[8.6,1.5,3.2],l=[.4,5.2,-5],f=62,r=-1),dict(n=36,p=[10.4,1.5,-4.4],l=[0,5.4,-4.2],f=62,r=6)],shake=[[1,1.4,.8,3],[13,1.2,.8,3]]),shutter=.5,shadow=70,lamps=6,recolor={'#8a4a0e':['#e8901c','smooth'],'#ffc233':['#ffc23a','smooth'],'#fff6d2':['#ffe08a','neon']}))
