import json,sys,subprocess
sys.path.insert(0,"/root/gp/new"); import solve as V
exec(open("/root/gp/new/s1.py").read().split("S=[]")[0])
hero=json.load(open("/root/gp/new/hero.json"))
cam={"p":[.2,2.6,-6.9],"l":[-.1,4.45,0],"f":58,"roll":-4}
MP=((2.0,-.2,-1.5),-6,1); OP=((-2.2,-1.7,2.1),-4,2.1)
h0=dict(Waist=[-12,14,0],Neck=[-2,-12,5],ShoulderR=[68,20,4],ElbowR=[4,0,0],ShoulderL=[30,10,-20],ElbowL=[60,0,0],HipL=[18,0,-6],HipR=[-18,0,8],KneeL=[-16,0,0],KneeR=[-10,0,0])
hs,e=V.solve(V.MAN,h0,{"ShoulderR":(1,1,1),"ElbowR":(1,0,0),"ShoulderL":(1,1,1),"ElbowL":(1,0,0),"Neck":(1,1,0)},MP,[("WristR",(.155,.73,3.1),30),("WristR",("dir",(0,-1,0),(-.25,-.15,-1)),1),("WristL",(.46,1.0,4.2),20),("Head",("face",-14,2),2)],cam); print("hero",round(e,3),hs)
o0=dict(Body=[-4,0,0],Chest=[-10,10,5],Head=[-4,-6,-6],Jaw=[-44,0,0],ArmL=[60,0,-6],HandL=[14,0,0],ArmR=[96,0,58],HandR=[50,0,0])
P=[["Kit/Standin.luau","\t-- the aura walk, over whatever else it does","hero1",hs]]
for i,(gl,dl,gr,dr) in enumerate([((.93,.84,5.2),(0,0,-1),(.12,.17,7.0),(0,0,-1)),((.93,.84,5.2),(0,-1,0),(.12,.17,7.0),(0,-1,0)),((.90,.90,4.6),(0,0,-1),(.10,.14,6.4),(0,0,-1)),((.96,.72,5.4),(0,-1,0),(.12,.20,6.6),(0,0,-1))]):
    s,e=V.solve(V.OGRE,o0,{"ArmL":(1,1,1),"HandL":(1,0,0),"ArmR":(1,1,1),"HandR":(1,0,0),"Head":(1,1,0)},OP,[("HandL",gl,30),("HandL",("dir",dl,(.15,0,-1)),1),("HandR",gr,30),("HandR",("dir",dr,(-.1,-.1,-1)),1),("Head",("face",12,1),3)],cam); print("ogre",i,round(e,3),s)
    P.append(["Looks/Beasts/frostmaul.luau",'\tTier(s, "rare"',f"p{i+1}",s])
json.dump(P,open("/root/gp/new/poses.json","w")); S=[]
for c in ("p1","p2","p3","p4"): S.append(dict(name=c,cam=cam,things=[man(list(MP[0]),MP[1],"hero1",.5),book([-.4,2.5,-2.9],-8,.46),B("frostmaul",list(OP[0]),OP[1],OP[2],c,.5,watch=False)],render=R(extra="~/gp/new/hero.py",hero=hero,lamps=lamps())))
json.dump(S,open("/root/gp/new/s6.json","w"))
subprocess.run("python3 /root/gp/new/poses.py && cd /tmp/bl/tree && ~/bpn/tools/bin/rojo build default.project.json -o ~/bpn/dist/look.rbxl",shell=True,check=True)
