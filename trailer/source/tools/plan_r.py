# The rebirth under the Rebirth Bell of the town, the way the game plays it (Controllers/Reborn): only the player in the well of
# light, the robe loses its colour, pages close, burst on the beat, five golden quills open behind the back. Needs bpn17.
import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from shotlib import *
WORLD=sys.argv[1] if len(sys.argv)>1 else 'hill_night'
B=27 # the picture of the burst: 1089+27 = 1116 = beat 93
sp=[[0,2.1],[13,2.0],[21,1.3,'smooth'],[B-1,.7],[B,1.1],[B+2,2.5,'smooth'],[B+9,2.4],[B+13,.55,'smooth'],[60,.4]]
def speed(n):
    for (a,x,*_),(b,y,*h) in zip(sp,sp[1:]):
        if n<b:
            q=(n-a)/(b-a); h=sp[[k[0] for k in sp].index(a)][2:] ; q=q*q*(3-2*q) if h and h[0]=='smooth' else q; return x+(y-x)*q
    return sp[-1][1]
T0=2.105-sum(speed(n) for n in range(1,B+1))/30
print('starts at',round(T0,3),'ends at',round(T0+sum(speed(n) for n in range(1,52))/30,3))
me=dict(kind='man',turn=0,clan='lanternMoths',element='fire',wind=[3,4,9])
save('rebirth',dict(world=WORLD,origin=[267,50.75,84],turn=90,veil=[267,84,6],frames=54,fps=30,lead=round(T0+.3,3),t0=round(T0,3),speed=sp,
  things=[dict(me,at=[0,0,0],rank=8,path=[[.4,0,0,0,0,0,0,'smooth'],[1.9,0,.9,0,0,0,0]],till=2.1,act=[[.15,'colour',0]]),
          {**dict(me,at=[0,.9,0],rank=9,play=[[2.11,'call']],act=[[2.12,'blow',[0,26,4]],[2.45,'colour',1]]),'from':2.1,'colour':0.001}],
  fx=[dict(id='chapter.reborn',t=0,word='5',element='fire',root=[0,0,0,0],to=[0,0,0],under=[1,2])],
  recolor={'#e2b04a':['#c4680a','neon'],'#ffe3a0':['#f0c070','neon'],'#ff7a1a':['#ff7a1a','neon']},
  cam=dict(sway=.25,floor=-.7,keys=[
    dict(n=0,l=[0,3.2,0],o=[127,8.6,-2.3],f=62,r=-12),dict(n=10,l=[0,3.4,0],o=[152,8.8,-2.0],f=62,r=-6),dict(n=20,l=[0,3.7,0],o=[175,8.3,-1.8],f=60,r=0),dict(n=B-1,l=[0,3.8,0],o=[180,7.6,-1.7],f=57,r=1.5),
    dict(n=B,l=[0,4.0,0],o=[180,7.6,-1.9],f=62,r=2,cut=True,e='out3'),dict(n=B+11,l=[0,4.8,0],o=[186,8.6,-4.2],f=64,r=5),dict(n=53,l=[0,5.0,0],o=[194,7.3,-4.3],f=62,r=8)],
    shake=[[B,3.2,2.2,.9]]),
  shutter=.5,shadow=50,lamps=6,nofolk=True,hide=[dict(c='#947854',k='cyl')],
  extra=dict(embers=[dict(n=90,at=[0,5,0],box=[24,14,24],rise=2.4,size=.26,c=['#ffb04a','#ffd98a','#ffe7b8'],b=5)],
    lights=[dict(at=[1.8,1.6,-5.0],c='#ffc27a',r=11.5,power=1.5),dict(at=[0,5.8,3.4],c='#ffa63a',r=12,power=2.6)])))
