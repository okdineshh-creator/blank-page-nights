import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from shotlib import *
# five great spells, each strikes at picture 8; the camera always swings the same way so that one swing runs into the next
def s2(e,a,clan,a0,a1,light='night',d0=36,d1=26,r0=16,r1=-14,ring=3,f=62,hit=.6,**k):
    s=spell(a,e,'burst',22,dict(keys=[dict(n=0,l=[0,8,0],o=[a0,d0,-6.2],f=f,r=r0),dict(n=8,l=[0,7,0],o=[a0+(a1-a0)*.55,(d0+d1)/2-2,-5],f=f-4,r=(r0+r1)/2),dict(n=22,l=[0,9,0],o=[a1,d0+4,-6.5],f=f+16,r=r1)],shake=[[8,3.2,6,1]]),
        t0=hit-8/30,hit=hit,to=(0,0,0),n=12,spread=17,clan=clan,light=light,ring=ring,rank=9,fly=2.0,**k)
    s['things'][1].update(at=[-2.4,4.6,-1.6],scale=1.1); s['fx'][0]['to']=[0,0,-3]
    return s
save('s_fire',s2('fire','chimewick','lanternMoths',215,140))
save('s_water',s2('water','saltstair','saltHerons',205,140,d0=58,d1=54,f=52))
save('s_frost',s2('frost','mirrorwinter','pennyHares',220,145))
save('s_storm',s2('storm','kiteReach','thornOwls',210,135,light='night'))
save('s_sound',s2('sound','chimewick','pennyHares',30,-45,light=None))
save('s_glass',s2('glass','kilnDeep','thornOwls',150,95,d0=44,d1=40,f=56,clear=[[0,-1112,80,20]]))
