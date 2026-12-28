# The new main picture, second version: the hero with the burning fist and the Infernal Overlord, the fire book between them.
#   python dev.py [variants.json]   writes new/dev.json (scenes for sketch.py) and builds the game file with the poses
import json, sys, numpy as np
src=open("/root/gp/new/main.py").read(); exec(src.split("def make(")[0])
LORD={"Hips":(None,(0,5.3,0)),"Waist":("Hips",(0,.8,0)),"Chest":("Waist",(0,1.3,0)),"Neck":("Chest",(0,2.6,-.1)),"Head":("Neck",(0,.15,0))}
for k,s in ((1,"R"),(-1,"L")): LORD.update({"Arm"+s:("Chest",(k*2.42,2.05,0)),f"Arm{s}b":("Arm"+s,(k*.92,-2.2,0)),"Hand"+s:(f"Arm{s}b",(0,-2.35,0))})
def lua(name,keys,wing,crown,faces="angry"):  # one line for the build tree: my still pose, wings left and right on their own
    r=[]
    for b,k in keys.items(): r.append(f"{b} = {{ {{ 0, {k[0]}, {k[1]}, {k[2]}"+"".join(f", {a} = {v}" for a,v in (k[3].items() if len(k)>3 else []))+" } }")
    q=lambda t,L,v: f'w({t}, {{ {{ 0, {v[0]}, {v[1]}, {v[2]} }} }}, "{L}"); '
    return ('do local k: any = { '+", ".join(r)+' }; local function w(t: any, q: any, L: string) local o: any = {}; wings(o, t, q); for n, v in o do if string.sub(n, #t.name + 1, #t.name + 1) == L then k[n] = v end end end; '
      +q("HIGH","L",wing["HL"])+q("HIGH","R",wing["HR"])+q("LOW","L",wing["LL"])+q("LOW","R",wing["LR"])+f'k.Crown = {{ {{ 0, {crown[0]}, {crown[1]}, {crown[2]}, y = {crown[3]} }} }}; s:clip("{name}", {{ length = 9, hold = true, fade = 0, keys = k, faces = {{ {{ 0, "{faces}" }} }} }}) end')
def make(nm,head=(.715,.40,8.6),face=(-12,-16),roll=0,lean=(-8,-6,-10),twist=(0,0,0),turn=-2,scale=1.1,hand=(.90,.74,5.0),claw=(.15,.75,-.65),palm=(-.1,-.55,-.8),other=(.52,1.02,8.0),wing=None,crown=(-8,0,5,-.7),bk=(.502,.55,4.0),bks=.37,bkt=-8,tier=2,
         face_l=640,lord_l=850,pink=8000,rim=3000,fill=0,cyan=1100,back=4500,gold=2600,glove=('#1d1440','#33246e','#8f7bf0'),pages=None,n=1,sky=SKY,tones=None,fires=None,hero_=None,devil=None,lamps_=None,points_=None,flare=.8,embers=30,claw_l=50,**f_):
    base=dict(Hips=[lean[0],twist[0],0],Waist=[lean[1],twist[1],0],Chest=[lean[2],twist[2],0],Neck=[18,0,0],Head=[0,0,roll],ArmL=[52,0,-18],ArmLb=[52,0,0],HandL=[20,0,0],ArmR=[14,0,26],ArmRb=[30,0,0],HandR=[8,0,0])
    f=V.fk(LORD,base,(0,0,0),turn,scale); at=spot(*head)-f["Head"][1]; pl=(tuple(at),turn,scale)
    # the head bone sits at the chin; what should stand at the given place is the middle of the face
    ex={"HandL":(0,-1.0,-.3),"HandR":(0,-1.0,-.3),"Head":(0,1.1,-.6)}
    goals=[("HandL",hand,30),("HandL",("dir",(0,-1,0),claw),1.2),("HandL",("dir",(0,0,-1),palm),1.0),("HandR",other,6),("Head",("face",*face),4)]
    s=dict(base)
    for _ in range(3):
        s,e=V.solve(LORD,s,{"ArmL":(1,1,1),"ArmLb":(1,0,0),"HandL":(1,1,1),"ArmR":(1,0,1),"Neck":(1,1,0)},pl,goals,cam,keep=.0002,extra=ex)
        M_,p_=V.fk(LORD,s,*pl)["Head"]; at=np.array(pl[0])+spot(*head)-(p_+M_@np.array(ex["Head"])*scale); pl=(tuple(at),turn,scale)
    print(nm,round(e,3),{k:v for k,v in s.items()})
    M_,p_=V.fk(LORD,s,*pl)["Head"]; E_=[C_.see(p_+M_@(np.array([k*.425*1.2,.09*1.3+1.14,-1.12])*scale)) for k in (1,-1)]; dx=(E_[1][0]-E_[0][0])*16/9; dy=E_[1][1]-E_[0][1]; an=float(np.degrees(np.arctan2(dy,dx))); print("eyes",[(round(float(q[0]),3),round(float(q[1]),3)) for q in E_],round(an,1))
    if flare: f_["flares"]=[dict(x=float(q[0]),y=float(q[1]),r=.055,len=.17,dir=an+k_*24,c="#ff5a26",a=flare,side=-k_) for q,k_ in zip(E_,(1,-1))]
    w=dict(HL=(1.0,0,0),HR=(1.0,0,0),LL=(.8,0,0),LR=(.8,0,0)); w.update(wing or {})
    keys=dict(s); keys.update({f"Leg{L}{b}":[0,0,0] for L in "LR" for b in ("","b")}); keys["PadL"]=[0,0,0]; keys["PadR"]=[0,0,0]
    P.append(["Looks/Beasts/overlord.luau",'\ts:clip("idle", {',f"p{n}",None,lua(f"p{n}",keys,w,crown)])
    hero=dict(json.load(open("/root/gp/new/hero.json")),lord=3,hot=1.0,glove=list(glove),devil=devil or {},
      pages=pages if pages is not None else [[at_(.505,.27,5.6),[-10,20,24],{"size":[.62,.8]}],[at_(.555,.10,6.4),[10,-35,-30],{"size":[.6,.78],"bend":.5}],[at_(.47,.40,4.6),[25,40,-20],{"size":[.34,.44],"bend":.6}]],shards=[]); hero.update(hero_ or {})
    F=dict(fin,fire=[dict(z=2.9,fist=0.0,hot=.90,tongues=T2),dict(z=0,fist=.85,a=.92,hot=.92,tongues=FR2)]+(fires or []),lights=[dict(x=.12,y=.70,r=.34,c="#ff4a06",a=.34,z=3.6,near=.45)],clear=[[.20,.36,.36,.60],[.60,.20,.83,.52]],sky=sky,tones=tones or [[[3],.80,1.14]],bits=[dict(fin["bits"][0],colours=["#ff9a1a","#ff5a0a","#ffc44a"])]+([dict(n=embers,box=[.60,.03,1.0,.97],sizes=[.004,.012],colours=['#ff2a1a','#ff4a12','#ff7a22'],seed=23,stretch=2.6,power=3.2)] if embers else []),**f_)
    lord=B("overlord",[float(v) for v in at],turn,scale,f"p{n}",.5,watch=False)
    L=lights(face=face_l,ogre=lord_l,cyan=cyan,back=back,pink=pink,gold=gold)+([{"at":[1.5,8.8,6.2],"to":[-3.2,6.0,1.0],"c":"#ff9436","power":rim,"size":1.5}] if rim else [])+(lamps_ or [])
    return dict(name=nm,cam=cam,things=[man(list(MP[0]),MP[1],"hero1",.5),dict(book(at_(*bk),bkt,bks),tier=tier),lord],render=R(extra="~/gp/new/devil.py",hero=hero,lamps=L,points=[{"at":[1.6,3.4,-3.7],"c":"#ff7420","power":20,"size":.5},{"at":[3.4,2.6,-4.3],"c":"#ff8a2a","power":30,"size":.5}]+([{"at":at_(.93,.86,5.9),"c":"#ff3008","power":claw_l,"size":.7}] if claw_l else [])+(points_ or []),sun=.35,ambient=.42),finish=F)
P=[p for p in json.load(open("/root/gp/new/poses.json")) if p[2]=="hero1"]
if __name__=="__main__":
    kw=json.load(open(sys.argv[1])) if len(sys.argv)>1 else [{}]
    S=[make(k.pop("nm",f"v{i}"),n=i+1,**k) for i,k in enumerate(kw)]
    json.dump(P,open("/root/gp/new/poses.json","w")); json.dump(S,open("/root/gp/new/dev.json","w"))
    subprocess.run("python3 /root/gp/new/poses.py && cd /tmp/bl/tree && ~/bpn/tools/bin/rojo build default.project.json -o ~/bpn/dist/look.rbxl",shell=True,check=True,stdout=subprocess.DEVNULL)
