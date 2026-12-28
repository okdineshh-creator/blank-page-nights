import json
exec(open("/root/gp/new/s6.py").read().split("h0=dict")[0])
def lights(p=1,face=900,fire=110,cyan=1500,ogre=1500,back=9000,pink=6000,gold=3500):
    return [{"at":[5.0,8.0,-8.5],"to":[1.9,4.4,-2],"c":"#fff1df","power":face*p,"size":3},{"at":[-.2,8.0,1.6],"to":[1.9,4.6,-2],"c":"#4fdcff","power":cyan*p,"size":1.6},{"at":[7.5,6.5,5.5],"to":[2.0,4,-1.5],"c":"#ff8f2e","power":gold*p,"size":3},
            {"at":[-5.5,8.5,-7.5],"to":[-2.6,4.6,-.6],"c":"#d5e4ff","power":ogre*p,"size":3},{"at":[-10,7,7],"to":[-2.6,4.6,-.4],"c":"#ff62c8","power":pink*p,"size":4},{"at":[1,15,10],"to":[0,5,0],"c":"#ffb35c","power":back*p,"size":5}]
points=[{"at":[1.6,3.4,-3.7],"c":"#ff7420","power":60,"size":.5},{"at":[3.2,2.6,-4.3],"c":"#ff8a2a","power":45,"size":.5}]
S=[]
for nm,kw in (("a",{}),("b",dict(face=1600,ogre=2600))):
    S.append(dict(name=nm,cam=cam,things=[man(list(MP[0]),MP[1],"hero1",.5),book([-.4,2.5,-2.9],-8,.46),B("frostmaul",list(OP[0]),OP[1],OP[2],"p2",.5,watch=False)],render=R(extra="~/gp/new/hero.py",hero=hero,lamps=lights(**kw),points=points,sun=.6,ambient=.55)))
json.dump(S,open("/root/gp/new/s7.json","w"))
