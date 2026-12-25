import json,sys
S={}
W=lambda a,l="": json.load(open(f"/root/bpn/out/world/{a}{l}.json"))["env"]
def env(a,l="",**k): e=W(a,l); e.update(k); return e
B=lambda id,at,turn,scale,clip,time,**k: dict(kind="Beasts",id=id,at=at,turn=turn,scale=scale,big=True,clip=clip,time=time,**k)
S["call"]={"area":"chimewick","turn":300,"cam":{"p":[2.5,1.7,-17.6],"l":[-1.4,11.1,12],"f":50},
 "things":[
  B("duskwyrm",[-4.8,-1,25],-8,2.05,"special",1.75,watch=[3,3,-10]),
  {"kind":"man","at":[4.6,0,0],"turn":166,"rank":9,"clan":"lanternMoths","element":"storm","clip":"call","time":.6,"wind":[30,7,-12]},
  {"kind":"Grimoires","id":"kiteAlmanac","at":[4.4,8.2,1.4],"turn":0,"tier":2,"scale":.75,"clip":"basic","time":.2}],
 "fx":[],
 "render":{"sunAt":[-.24,.78,1],"env":env("chimewick",".sunset",glow=1.05,cover=.5,sunSize=.0,top="#1f1f5c",mid="#7a4f86"),"sun":2.4,"ambient":.7,"haze":2.6,"foglight":.85,"fog":"#b9706e","open":[[.30,0,.80,.62,70]],"look":1.6,
  "lamps":[{"at":[18,12,-8],"to":[-5,17,22],"c":"#8f7bff","power":34000,"size":10},{"at":[-3,6,-12],"to":[-4,20,20],"c":"#ffd9b0","power":3600,"size":7,"spread":50},{"at":[-22,10,-6],"to":[-5,16,22],"c":"#ff9f5a","power":15000,"size":8},{"at":[-4,7,-14],"to":[4.6,3,1],"c":"#ffd7a0","power":800,"size":4,"spread":60}],"points":[{"at":[4.4,7.6,-.4],"c":"#d8b8ff","power":500,"size":.6}]}}
S["leap"]={"area":"chimewick","turn":60,"cam":{"p":[.2,2.0,-21],"l":[-.4,7.9,6],"f":46},
 "things":[
  B("emberhound",[2.6,-2.2,1],62,2.5,"ultimate",.62),
  {"kind":"man","at":[9.0,0,-5],"turn":120,"rank":8,"clan":"lanternMoths","element":"fire","clip":"cast","time":.22,"wind":[30,4,8]},
  {"kind":"Grimoires","id":"hearthbook","at":[6.5,3.9,-6.4],"turn":20,"tier":1,"scale":.5,"clip":"basic","time":.2},
  {"kind":"Knights","id":"ringer","at":[-8.0,1.4,-5],"rot":[24,-60,-14],"scale":1.2,"clip":"hurt","time":.12},
  {"kind":"Knights","id":"ringer","at":[-11.4,6.6,-1],"rot":[30,-60,34],"scale":1.2,"clip":"fall","time":.4},
  {"kind":"Knights","id":"ringer","at":[-4.4,4.6,6],"rot":[-20,-80,-30],"scale":1.1,"clip":"fall","time":.3}],
 "fx":[{"id":"fire.skill1","from":[0,3,0],"to":[-10.5,0,9],"time":.32,"hit":.2}],
 "render":{"env":env("chimewick",".night"),"sun":1.6,"ambient":1.0,"look":1.8,"bare":[[-2,-10,9,2]],"lamps":[{"at":[-12,5,-11],"to":[-1,8,1],"c":"#ff9a4a","power":8000,"size":6},{"at":[16,18,14],"to":[2,6,0],"c":"#7fa2ff","power":20000,"size":8}],"points":[{"at":[-6.4,8.6,-1.6],"c":"#ff7a1e","power":2600,"size":.7},{"at":[-9.5,4,4],"c":"#ff7a1e","power":4500,"size":1.2}],
  "sparks":[{"t":"fire","at":[-10,1,9],"to":[-10.4,11,9],"n":46,"size":4.6,"spread":2.6,"c":["#ff6a14","#ff9a2a","#ffd36a","#ff4a10"],"a":.75,"b":1.6,"fade":.55},{"t":"fire","at":[9,4,4],"to":[1,7,2],"n":26,"size":2.6,"spread":1.0,"c":["#ff6a14","#ff9a2a","#ff4a10"],"a":.6,"b":1.5},{"t":"spark","at":[8,2,-4],"to":[-14,12,0],"n":70,"size":.42,"spread":3.4,"c":["#ffb04a","#ffdf9a","#ff7a2a"],"a":1,"b":5}]}}
S["boss"]={"area":"kilnDeep","turn":0,"cam":{"p":[0,2.0,-27],"l":[0,10.8,6],"f":50},
 "things":[
  {"kind":"Bosses","id":"kilnjaw","at":[12,0,6],"turn":46,"scale":1.42,"clip":"attack2","time":.55},
  B("drownlight",[-11,4.2,4],0,2.5,"attack",.38,rot=[10,-62,0]),
  {"kind":"man","at":[-.8,0,-9],"turn":176,"rank":8,"clan":"saltHerons","element":"water","clip":"call","time":.6,"wind":[-26,6,-10]},
  {"kind":"Grimoires","id":"tideAtlas","at":[-.8,7.8,-8],"turn":0,"tier":1,"scale":.55,"clip":"basic","time":.2}],
 "fx":[],
 "render":{"sun":1.6,"ambient":.75,"haze":1.8,"look":1.7,"open":[[.2,0,.8,.45,40]],"bare":[[0,-16,10,2]],"lamps":[{"at":[-10,14,-18],"to":[-10,8,4],"c":"#63c8ff","power":9000,"size":7,"spread":70},{"at":[16,16,-20],"to":[11,11,6],"c":"#ff9a5a","power":4200,"size":7,"spread":60},{"at":[4,8,-22],"to":[-.8,3,-9],"c":"#bfe4ff","power":330,"size":4,"spread":50}],"points":[{"at":[-.8,7.4,-10],"c":"#7fd8ff","power":500,"size":.5}]}}
S["ranks"]={"area":"chimewick","turn":240,"cam":{"p":[0,3.4,-31],"l":[-.2,10.8,4],"f":47},
 "things":[
  B("emberhound",[14.8,0,-4],50,1.75,"special",.6),
  B("shardtail",[7.6,0,-1],44,1.35,"idle",.5),
  B("hollowstag",[-.2,0,4],24,1.55,"idle",.5,watch=[4,7,-31]),
  B("duskwyrm",[-14.2,0,10],12,1.8,"special",1.75)],
 "fx":[],"render":{"sunAt":[.5,.5,.8],"env":env("chimewick",".sunset",glow=1.2,cover=.5,top="#1d1b52",mid="#5a3f8a",sunSize=0),"sun":1.8,"ambient":.9,"haze":2.2,"fog":"#6a4a86","look":1.6,"bare":[[0,-18,14,2]],"open":[[0,0,1,.45,60]],"lamps":[{"at":[2,20,-30],"to":[-2,8,4],"c":"#d8ccff","power":30000,"size":12}]},
 "grade":{"text":[{"t":"F","x":.15,"y":.33,"size":.16,"font":"oswald700"},{"t":"C","x":.325,"y":.33,"size":.19,"font":"oswald700"},{"t":"A","x":.505,"y":.13,"size":.22,"font":"oswald700"},{"t":"SS","x":.682,"y":.13,"size":.25,"font":"oswald700"}]}}
S["frost"]={"area":"mirrorwinter","turn":178,"cam":{"p":[1.5,1.6,-18],"l":[-.4,11.0,12],"f":54},
 "things":[
  B("hollowstag",[-5.6,0,15],-56,2.25,"ultimate",1.72),
  {"kind":"man","at":[6.6,0,-3],"turn":158,"rank":8,"clan":"saltHerons","element":"frost","clip":"cast","time":.22,"wind":[30,5,-12]},
  {"kind":"Grimoires","id":"frostPsalter","at":[3.6,4.3,-2.2],"turn":-4,"tier":2,"scale":.6,"clip":"basic","time":.2}],
 "fx":[],
 "render":{"env":env("mirrorwinter",".night",top="#0a1038",mid="#27357a"),"clear":[[0,-231.6,3,-1]],"sun":1.2,"ambient":.8,"haze":1.3,"fog":"#4a62b8","hazemost":.8,"neonhaze":0,"worldneon":2.0,"look":1.35,"bare":[[0,-12,9,2]],"lamps":[{"at":[16,14,-8],"to":[-3,14,15],"c":"#c8f2ff","power":26000,"size":8},{"at":[-16,20,36],"to":[-3,18,15],"c":"#a07cff","power":30000,"size":8},{"at":[12,20,36],"to":[-3,18,15],"c":"#6affd8","power":26000,"size":8}]}}
IC={"size":[1024,1024],"fx":[]}
S["i_wyrm"]={**IC,"area":"chimewick","turn":300,"cam":{"on":{"thing":1,"bone":"Head","off":[0,1.2,0],"from":[1.2,-3.0,-10.6]},"p":[0,0,-20],"l":[0,5,0],"f":43},
 "things":[B("duskwyrm",[0,0,0],8,1.0,"special",1.75,watch=[2,8,-20])],
 "render":{"noworld":True,"sunAt":[-.06,.5,1],"env":env("chimewick",".sunset",glow=1.3,cover=.36,sunSize=0.0,top="#1f1f5c",mid="#6a3f86",low="#ff9a4a"),"sun":2.0,"ambient":.75,"haze":0,"look":1.6,"lamps":[{"at":[9,12,-14],"to":[0,16,0],"c":"#a08cff","power":7000,"size":5},{"at":[-3,4,-14],"to":[0,17,0],"c":"#ffe0c0","power":1500,"size":4}]}}
S["i_hound"]={**IC,"area":"chimewick","turn":60,"cam":{"on":{"thing":1,"bone":"Head","off":[-1.7,-.1,-.6],"from":[-3.0,-1.9,-8.6]},"p":[0,0,-20],"l":[0,5,0],"f":44},
 "things":[B("emberhound",[0,0,0],58,2.0,"ultimate",.6)],
 "render":{"noworld":True,"sunAt":[.9,.10,.8],"env":env("chimewick",".night",glow=2.6,cover=.3,sun="#ff6a1a",light="#ffb27a",top="#0a0b3c",mid="#1c1a78",low="#5a2a96",stars=0),"sun":2.4,"ambient":.85,"haze":0,"look":1.9,"lamps":[{"at":[-9,5,-11],"to":[-2,9,-4],"c":"#ffa766","power":1900,"size":3},{"at":[5,19,8],"to":[-1,9,-2],"c":"#9db8ff","power":9000,"size":4}]}}
S["i_wyrm"]["render"]["env"].update(top="#14124a",mid="#4a2590",low="#ff6a3a",sun="#ff8a3a",cover=.0,glow=1.25)
S["i_hound"]["render"].update(points=[{"at":[-4.5,10.0,-2.0],"c":"#ff7a1e","power":420,"size":.35},{"at":[-2.2,8.2,-.5],"c":"#ff5a14","power":300,"size":.5}],
  sparks=[{"t":"fire","at":[-3.7,9.5,-1.9],"to":[-7.6,11.0,-2.6],"n":30,"size":1.15,"spread":.24,"grow":1.9,"start":.5,"c":["#ff4a08","#ff6a10","#ff8a1a","#ff3204"],"a":.5,"b":1.25,"fade":.45},{"t":"fire","at":[1.5,7.5,2.5],"to":[2.5,12,3],"n":40,"size":3.2,"spread":1.4,"c":["#ff5a14","#ff8a2a","#ff3a10"],"a":.45,"b":1.3,"fade":.6},
   {"t":"spark","at":[1,8,-1],"to":[-7,13,-4],"n":46,"size":.26,"spread":1.9,"c":["#ffb04a","#ffdf9a","#ff7a2a"],"a":1,"b":5}])
# Second round, 25 Dec 04:20 IST: the wyrm from the side (its skull and wing read at phone size), calmer lamps, the new cloth cape in a side wind
c=S["call"]; c["things"][0].update(turn=30,watch=[-20,9,-10],at=[-3.6,-1.4,17],scale=1.86); c["things"][1]["wind"]=[-14,5,-8]; c["cam"].update(f=52)
L=c["render"]["lamps"]; L[0].update(at=[26,22,8],to=[-2,14,17],power=42000); L[1].update(at=[-12,9,-10],to=[-9,18,12],power=500); L[2].update(at=[-24,14,-4],to=[-6,14,17],power=17000); L[3].update(power=600); c["render"]["points"][0]["power"]=60
c["grade"]={"rays":[{"x":.70,"y":.17,"a":.42,"reach":.72,"core":.16,"from":.9}]}
# the sun stands behind the wyrm's neck, so that at phone size a blue monster stands before a golden sky (tried five lights, 25 Dec 04:30 IST)
S["ranks"]["grade"]={}  # no letters: "A" next to "SS" reads as a rude word, and a big "SS" beside a dark sun with rays can be taken for a hate symbol
R=c["render"]; R["env"].update(top="#14124a",mid="#4a2f86",glow=3.0); R.update(sunAt=[-.30,.36,1],fog="#8a4a86",hazemost=.62); L[0].update(power=90000,c="#6f8cff"); L[1]["power"]=700; L.append({"at":[-24,18,36],"to":[-4,13,17],"c":"#ffc46a","power":30000,"size":6})
b=S["boss"]["render"]; b["lamps"][2]["power"]=130; b["open"]=[[.2,0,.8,.45,40],[.08,0,.25,.32,26],[.76,0,.95,.33,26]]
b["lamps"]+=[{"at":[24,20,16],"to":[12,14,6],"c":"#ff8a3a","power":16000,"size":6},{"at":[-24,22,16],"to":[-11,12,4],"c":"#7fa8ff","power":16000,"size":6}]
l=S["leap"]; k=[t for t in l["things"] if t["kind"]=="Knights"][1]; k.update(at=[-9.6,7.6,1],scale=1.1)
l["render"]["lamps"][1]["power"]=30000; l["render"]["lamps"]+=[{"at":[4,5,-17],"to":[1.5,7,0],"c":"#fff0e2","power":600,"size":6,"spread":70},{"at":[14,6,-14],"to":[9,3,-5],"c":"#ffd0a0","power":700,"size":4,"spread":60}]
S["frost"]["render"]["lamps"][0].update(at=[17,25,8],power=24000)
h=S["i_hound"]["render"]; f={"t":"fire","add":.3,"turn":True}
h["lamps"]=[{"at":[-7,10,-15],"to":[-2,9,-3],"c":"#ffe6cc","power":1500,"size":3},{"at":[7,17,9],"to":[-1,9,-2],"c":"#8f8bff","power":15000,"size":4},{"at":[-9,1,-6],"to":[-1,7,-2],"c":"#ff7a2a","power":900,"size":2}]
h["sparks"]=[{**f,"at":[-3.4,9.3,-1.7],"to":[-8.2,11.2,-1.0],"n":26,"size":1.7,"spread":.34,"grow":2.1,"start":.35,"c":["#ff5a08","#ff6a10","#ff4204"],"a":.85,"b":1.7,"fade":.25},
 {**f,"at":[-2.9,9.2,-1.9],"to":[-7.4,10.9,-1.4],"n":26,"size":1.0,"spread":.2,"grow":2.0,"start":.35,"c":["#ffb52a","#ffd257","#ff9a1a"],"a":.9,"b":2.6,"fade":.35,"seed":9},
 {**f,"at":[-2.7,9.1,-1.9],"to":[-5.4,10.2,-1.8],"n":16,"size":.7,"spread":.12,"grow":1.7,"start":.3,"c":["#fff0b0","#ffe07a"],"a":.95,"b":3.6,"fade":.3,"seed":12},
 {"t":"spark","at":[1,8,-1],"to":[-7,13,-4],"n":34,"size":.26,"spread":1.9,"c":["#ffb04a","#ffdf9a","#ff7a2a"],"a":1,"b":5}]
w=S["i_wyrm"]; w["things"][0].update(turn=48,watch=[-30,14,-14]); w["cam"]={"on":{"thing":1,"bone":"Head","off":[-.6,1.5,0],"from":[1.0,-1.7,-8.6]},"p":[0,0,-20],"l":[0,5,0],"f":42}
w["render"]["lamps"]=[{"at":[-6,20,-14],"to":[-2,16,-3],"c":"#ffe6d2","power":3000,"size":4},{"at":[10,16,4],"to":[0,16,0],"c":"#8f7bff","power":14000,"size":5}]
# Third round, 25 Dec 04:46 IST: the wyrm roars, its open mouth reads at 72 pixels where the closed one did not
w["things"][0].update(clip="ultimate",time=.6); w["cam"]["on"]["off"]=[.5,.75,0]; w["cam"]["f"]=37
# Fourth round, 25 Dec 04:55 IST: every beast as tall as it really gets in a fight. It comes closer to the camera instead, so it fills the picture
# as before: scaling a thing about the camera changes nothing in the picture except what stands in front of what.
FIGHT={"F":8,"E":9.7,"D":11.4,"C":13.1,"B":14.9,"A":16.6,"S":18.3,"SS":20}  # studs, a player is 5.5
TALL={"emberhound":(5.3,"F"),"shardtail":(7.48,"C"),"drownlight":(7.64,13.77),"hollowstag":(10.45,"A"),"duskwyrm":(17.64,17.8),"kilnjaw":(15.6,15.6)}  # height at scale 1, and the rank; a boss has its own height, and two beasts with wide wings or fins stay lower than their rank (WIDE in Controllers/Pose.luau, version 13)
def closer(s,i,lamps=(),fly=False,push=1.0):
    t=s["things"][i]; cam=s["cam"]["p"]; tall,r=TALL[t["id"]]; new=(FIGHT[r] if r in FIGHT else r)/tall; k=new/t["scale"]*push
    near=lambda q:[round(c+k*(x-c),3) for c,x in zip(cam,q)]
    a=near(t["at"]); a[1]=a[1] if fly else round(k*t["at"][1],3); t.update(at=a,scale=round(new,3))
    if t.get("watch"): t["watch"]=near(t["watch"])
    for n in lamps:
        o=s["render"]["lamps"][n]; o.update(at=near(o["at"]),to=near(o["to"]),power=round(o["power"]*k*k),size=round(o.get("size",4)*k,2))
closer(S["call"],0,lamps=(0,1,2,4))
S["call"]["grade"]["rays"][0]["y"]=.25  # the rays start at the eclipse
closer(S["boss"],0,lamps=(1,3)); closer(S["boss"],1,lamps=(0,4),fly=True)
closer(S["leap"],0,lamps=(0,1,2),fly=True)
closer(S["frost"],0,lamps=(0,1,2))
closer(S["ranks"],0); closer(S["ranks"],3)
g=S["ranks"]["things"]; g[0].update(at=[14.3,0,-7.7]); g[1].update(at=[9.0,0,-1]); g[2].update(at=[2.6,0,4]); g[3].update(at=[-8.7,0,-7.5],turn=-14,watch=[-8,7,-31])  # the wyrm in front with both wings open, the stag beside its wing
S["boss"]["things"][0].update(turn=70,at=[8.9,0,-3.4]); S["boss"]["render"]["lamps"][1]["power"]*=.8; S["boss"]["render"]["lamps"][3]["power"]*=1.6  # fist towards the camera; from the front, brightly lit, the two round lumps on his chest look wrong
S["leap"]["render"]["lamps"][0]["power"]*=1.35; S["leap"]["render"]["lamps"][2]["power"]*=1.2
# Fifth round, 25 Dec 05:55 IST: version 13 of the game. The books have dark pages now, so the main picture holds a burning Hearthbook: it stands out
# from the blue wing. No book is larger than in the game (0.64 seen from far away, BOOK in Controllers/Pose.luau). "seed" fixes where creatures look.
S["call"]["things"][1]["element"]="fire"; S["call"]["things"][2].update(id="hearthbook",at=[4.3,8.1,-1.6],scale=.64); S["call"]["render"]["points"][0].update(at=[4.3,7.6,-3.2],c="#ffb060")
g[3]["at"]=[-9.5,0,-7.5]; g[2]["at"]=[3.1,0,4]; S["ranks"]["seed"]=5
S["call"]["render"]["open"].append([.65,.58,.70,.84,200]); S["frost"]["render"]["open"]=[[.65,.33,.73,.375,400]]  # a chain on the horizon that looks like a road sign, and four far ice balls
if __name__=="__main__":
    for k in sys.argv[1:] or list(S): json.dump(S[k],open(f"specs/{k}.json","w"))
