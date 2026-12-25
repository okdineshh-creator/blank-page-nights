import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from shotlib import *
B=['matchbook','raindropReader','bellHymnal','mudbound','thousandFolds','tidepoolTales','windbound','kiteAlmanac','rootbound','moltenLedger','tideAtlas','frostPsalter','hollowHive','looseLeaf','moonlessVerse']
F=66; L=F/30
th=[dict(kind='man',at=[0,0,0],turn=0,rank=9,clan='lanternMoths',element='fire',play=[[1.28,'call']],wind=[-5,4,12])]
# the chosen one leaves the ring and lands in the hand
def ring(i,n,rad,y,vel,a0,wob=.8,size=1.15):
    k=[]
    for j in range(int((L+.6)*12)+1):
        t=-.5+j/12; a=a0+i/n*360+vel*t; r=math.radians(a)
        k.append([round(t,3),round(math.sin(r)*rad,3),round(y+wob*math.sin(i*2.1+t*2.4),3),round(math.cos(r)*rad,3),round(a,1),round(12*math.sin(i+t*2),1),round(14*math.sin(i*1.7+t*1.6),1)])
    return k
for i in range(8): th.append(dict(kind='Grimoires',id=B[i],at=[0,4,6],tier=2,scale=1.25,path=ring(i,8,6.6,4.6,64,0),play=[[-.4,'open',dict(hit=.2)]]))
for i in range(7): th.append(dict(kind='Grimoires',id=B[8+i],at=[0,8,10],tier=2,scale=1.5,path=ring(i,7,11,9.6,-46,20,1.2),play=[[-.4,'open',dict(hit=.2)]]))
h=ring(0,1,8.6,7.2,-150,300)
h=[k for k in h if k[0]<1.1]+[[1.45,1.9,5.2,-1.7,176,0,0],[3,1.9,5.3,-1.7,176,0,0]]
th.append(dict(kind='Grimoires',id='hearthbook',at=[1.9,5.2,-1.6],turn=170,tier=2,scale=.95,path=h,play=[[1.42,'basic']]))
hb=len(th)
s=dict(area='chimewick',world='chimewick_night',ring=1,turn=0,origin=[0,0,4],frames=F,fps=30,lead=.45,t0=0,speed=[[0,1]],things=th,
  fx=[dict(id='levelUp',t=1.46,**{'from':[1.9,5.2,-1.7]},to=[0,0,0],element='fire')],
  extra=dict(embers=[dict(n=150,at=[0,0,0],box=[34,18,34],rise=2,size=.34,c=['#ff8a2a','#ffb04a','#ffd98a','#8fd0ff','#b894ff'],b=5)],pages=[dict(n=26,at=[0,8,0],box=[26,14,26],size=.8,speed=.6)],
     lights=[dict(at=[0,9,0],c='#ffd9a0',r=30,power=5),dict(on=hb,off=[0,.5,-1],c='#ff9238',r=22,power=5,keys=[[0,0],[40,1],[44,14],[66,7]]),dict(at=[9,4,-9],c='#8f7bff',r=26,power=4)]),
  cam=dict(sway=.3,keys=[dict(n=0,l=[0,7,0],o=[330,27,9],f=66,r=-26),dict(n=16,l=[0,7,0],o=[262,17,1],f=74,r=14),dict(n=34,l=[0,6.4,0],o=[196,12.5,-2.6],f=70,r=-10),dict(n=46,l=[.8,5.6,-.6],o=[182,9,-1.6],f=56,r=-4),dict(n=66,l=[.9,5.7,-.6],o=[176,7.2,-1.5],f=50,r=3)]),shutter=.55,shadow=50,
  dof=[dict(n=0,z=20,power=.0,most=12),dict(n=36,z=12,power=.0,most=12),dict(n=48,at=dict(on=1,bone='Head'),power=.6,most=14),dict(n=66,at=dict(on=1,bone='Head'),power=.6,most=14)])
save('books',s)
