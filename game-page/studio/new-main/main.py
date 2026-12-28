# The new main picture: the hero with the burning fist, the ice ogre Frostmaul, the fire book between them.
#   python main.py [variants.json]   writes new/main.json (scenes for sketch.py) and builds the game file with the poses
import json, sys, numpy as np
src=open("/root/gp/new/s8.py").read(); exec(src.split("S=[dict(name")[0])
C_=V.Cam(cam)
def spot(x,y,far): return C_.e+C_.F*far+C_.R*((x-.5)*2*C_.t*C_.a*far)+C_.U*((.5-y)*2*C_.t*far)
at_=lambda x,y,far:[round(float(v),2) for v in spot(x,y,far)]
T2=T+[[[(.195,.985),(.12,.99),(.05,.97),(-.02,.90)],.06,21],[[(.06,.70),(.045,.60),(.07,.50),(.055,.40)],.045,22]]
FR2=[[[(.075,.93),(.035,.84),(.045,.74),(.03,.64)],.046,11],[[(.15,.665),(.125,.60),(.135,.52),(.12,.45)],.038,12],[[(.23,.78),(.25,.72),(.245,.66),(.262,.59)],.030,13],[[(.17,.985),(.21,.95),(.245,.90),(.262,.82)],.034,14],[[(.185,.90),(.205,.85),(.20,.80),(.215,.745)],.024,16]]
COLD=[[[(.78,1.0),(.745,.90),(.765,.79),(.735,.68)],.060,41],[[(.72,1.02),(.70,.95),(.715,.87),(.695,.80)],.045,42],[[(.86,1.0),(.835,.86),(.85,.70),(.82,.55)],.085,43],[[(.95,.70),(.985,.55),(.965,.42),(.995,.28)],.075,44],[[(.90,.60),(.925,.48),(.905,.38),(.93,.27)],.050,45],[[(1.0,.95),(1.01,.75),(.985,.58),(1.01,.44)],.08,46]]
SKY=[(0,"#fff6c4",2.6),(.12,"#ffe070",2.0),(.27,"#ffa326",1.45),(.43,"#ff5f1c",.95),(.60,"#c4265c",.55),(.82,"#571a86",.32),(1.15,"#1a0d55",.22)]
def make(nm,head=(.69,.36,8.6),face=(4,-3),jaw=-34,hand=(.885,.715,6.5),palm=(.35,-.15,-.9),bk=(.545,.56,4.0),bks=.46,bkt=-8,tier=4,skull="#45488a",eyemove=(0,-.03,-.10),eyesize=(1.2,1.45,1.1),hot=1.0,face_l=640,ogre_l=850,pink=8000,rim=3000,fill=70,fistlamp=30,glove=('#1d1440','#33246e','#8f7bf0'),flare=1.0,cold=8.1,pages=None,shards=None,n=1,sky=SKY,tones=None,**f_):
    base=dict(Body=[-4,0,0],Chest=[-10,8,4],Head=[0,-10,-4],Jaw=[jaw,0,0],ArmL=[40,0,-10],HandL=[10,0,0],ArmR=[20,10,14],HandR=[-10,0,0])
    f=V.fk(V.OGRE,base,(0,0,0),-2,2.1); at=spot(*head)-f["Head"][1]; pl=(tuple(at),-2,2.1)
    s,e=V.solve(V.OGRE,dict(base),{"ArmL":(1,1,1),"HandL":(1,1,1),"Head":(1,1,0)},pl,[("HandL",hand,30),("HandL",("dir",(0,0,-1),palm),1.5),("Head",("face",*face),4)],cam,keep=.0002); print(nm,round(e,3),s["Head"])
    P.append(["Looks/Beasts/frostmaul.luau",'\tTier(s, "rare"',f"p{n}",s])
    hero=dict(json.load(open("/root/gp/new/hero.json")),ogre=3,skull=skull,eyemove=list(eyemove),eyesize=list(eyesize),hot=hot,glove=list(glove) if glove else None,
      pages=pages if pages is not None else [[at_(.505,.27,5.6),[-10,20,24],{"size":[.62,.8]}],[at_(.555,.10,6.4),[10,-35,-30],{"size":[.6,.78],"bend":.5}],[at_(.47,.40,4.6),[25,40,-20],{"size":[.34,.44],"bend":.6}]],
      shards=shards if shards is not None else [[at_(.955,.40,5.6),.42,1],[at_(.90,.30,6.4),.34,2],[at_(.965,.17,6.0),.5,4],[at_(.86,.12,7.0),.26,6],[at_(.975,.56,5.0),.22,7],[at_(.76,.80,5.0),.2,8]])
    F=dict(fin,fire=[dict(z=2.9,fist=0.0,hot=.90,tongues=T2),dict(z=0,fist=.85,a=.92,hot=.92,tongues=FR2)]+([dict(z=cold,kind='cold',hot=.80,a=.72,cover=.75,tongues=COLD)] if cold else []),lights=[dict(x=.12,y=.70,r=.34,c="#ff4a06",a=.34,z=3.6,near=.45)],clear=[[.20,.36,.36,.60],[.57,.24,.80,.40]],sky=sky,tones=tones or [[[3],.80,1.14]],**f_)
    M_,p_=V.fk(V.OGRE,s,*pl)["Head"]; E_=[C_.see(p_+M_@(np.array([k*.41,.06,-.82])+np.array(eyemove))*2.1) for k in (1,-1)]; dx=(E_[1][0]-E_[0][0])*16/9; dy=E_[1][1]-E_[0][1]; an=float(np.degrees(np.arctan2(dy,dx)))
    if flare: F["flares"]=[dict(x=float(q[0]),y=float(q[1]),r=.050,len=.15,dir=an+k_*14,c="#7ffaff",a=1.1*flare,side=-k_) for q,k_ in zip(E_,(1,-1))]
    print("eyes",[(round(float(q[0]),3),round(float(q[1]),3)) for q in E_],round(an,1))
    ogre=B("frostmaul",[float(v) for v in at],-2,2.1,f"p{n}",.5,watch=False)
    return dict(name=nm,cam=cam,things=[man(list(MP[0]),MP[1],"hero1",.5),dict(book(at_(*bk),bkt,bks),tier=tier),ogre],render=R(extra="~/gp/new/hero.py",hero=hero,lamps=lights(face=face_l,ogre=ogre_l,cyan=1100,back=4500,pink=pink,gold=2600)+([{"at":[1.5,8.8,6.2],"to":[-3.2,6.0,1.0],"c":"#ff9436","power":rim,"size":1.5}] if rim else []),points=[{"at":[1.6,3.4,-3.7],"c":"#ff7420","power":20,"size":.5},{"at":[3.4,2.6,-4.3],"c":"#ff8a2a","power":fistlamp,"size":.5}]+([{"at":at_(.655,.60,6.2),"c":"#9cc4ff","power":fill,"size":.9}] if fill else []),sun=.35,ambient=.42),finish=F)
P=[p for p in json.load(open("/root/gp/new/poses.json")) if p[2]=="hero1"]
if __name__=="__main__":
    kw=json.load(open(sys.argv[1])) if len(sys.argv)>1 else [{}]
    S=[make(k.pop("nm",f"v{i}"),n=i+1,**k) for i,k in enumerate(kw)]
    json.dump(P,open("/root/gp/new/poses.json","w")); json.dump(S,open("/root/gp/new/main.json","w"))
    subprocess.run("python3 /root/gp/new/poses.py && cd /tmp/bl/tree && ~/bpn/tools/bin/rojo build default.project.json -o ~/bpn/dist/look.rbxl",shell=True,check=True,stdout=subprocess.DEVNULL)
