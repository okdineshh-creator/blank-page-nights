import json
env=dict(json.load(open("/root/bpn/out/world/chimewick.sunset.json"))["env"])
def R(**k):
    r={"noworld":True,"sunAt":[-.2,.35,1],"env":dict(env,cover=.25,glow=2.2,sunSize=0,top="#120f46",mid="#4b2a8e",low="#ff7a3a"),"sun":2.0,"ambient":.8,"haze":0,"look":1.7}
    r.update(k); return r
man=lambda at,turn,clip,time,**k: {"kind":"man","at":at,"turn":turn,"rank":9,"clan":"lanternMoths","element":"fire","clip":clip,"time":time,"wind":k.pop("wind",[24,6,16]),**k}
B=lambda id,at,turn,scale,clip,time,**k: dict(kind="Beasts",id=id,at=at,turn=turn,scale=scale,big=True,clip=clip,time=time,**k)
book=lambda at,turn=0,scale=.64,id="hearthbook",**k: {"kind":"Grimoires","id":id,"at":at,"turn":turn,"tier":2,"scale":scale,"clip":"basic","time":.2,**k}
lamps=lambda p=1:[{"at":[9,9,-9],"to":[0,5,2],"c":"#ffe2c0","power":1500*p,"size":4},{"at":[-14,16,14],"to":[0,8,2],"c":"#8f7bff","power":16000*p,"size":5},{"at":[14,14,16],"to":[2,8,4],"c":"#ff8a3a","power":16000*p,"size":5},{"at":[-9,5,-9],"to":[0,6,6],"c":"#8fa0ff","power":900*p,"size":4}]
S=[]
S.append(dict(name="colossus behind, cast",cam={"p":[1.0,1.7,-8.2],"l":[.3,4.6,0],"f":56},things=[man([-1.9,0,0],-8,"cast",.24),book([1.0,4.6,-.6],10),B("colossus",[2.2,0,13],6,1.85,"ultimate",.6,watch=[.5,2,-9])],render=R(lamps=lamps())))
S.append(dict(name="colossus attack",cam={"p":[1.0,1.7,-8.2],"l":[.3,4.6,0],"f":56},things=[man([-1.9,0,0],-8,"call",.6),book([1.0,4.6,-.6],10),B("colossus",[2.6,0,11],10,1.85,"attack",.35,watch=[.5,2,-9])],render=R(lamps=lamps())))
S.append(dict(name="drake wings",cam={"p":[1.0,1.7,-8.6],"l":[.3,5.2,0],"f":58},things=[man([-1.6,0,0],-8,"cast",.24),book([1.3,4.6,-.6],10),B("archdrake",[1.4,0,14],6,.78,"special",.6,watch=[.5,2,-9])],render=R(lamps=lamps())))
S.append(dict(name="hound",cam={"p":[.6,1.5,-8.0],"l":[.4,4.0,0],"f":56},things=[man([-2.3,0,0],-14,"cast",.24),book([-.2,4.7,-.4],10),B("emberhound",[3.4,0,4.0],24,1.85,"ultimate",.6,watch=[-2,3,-9])],render=R(lamps=lamps())))
json.dump(S,open("/root/gp/new/s1.json","w"))
