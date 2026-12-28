# the hero's head from two sides.  portrait.py out.jpg spp W H
import json,subprocess,sys
exec(open("/root/gp/new/s1.py").read().split("S=[]")[0])
out,SP,W,H=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); S=[]
hero=json.load(open("/root/gp/new/hero.json"))
for turn,off in ((-6,[.3,-.3,-6.0]),(-6,[4.2,.3,-4.4])):
    S.append(dict(name="hero",cam={"on":{"thing":1,"bone":"Head","from":off,"off":[0,.15,0]},"p":[0,4,-5],"l":[0,4,0],"f":36},things=[man([0,0,0],turn,"hero1",.5)],render=R(extra="~/gp/new/hero.py",hero=hero,lamps=lamps())))
json.dump(S,open("/root/gp/new/portrait.json","w"))
subprocess.run(["/tmp/bl/venv/bin/python","/root/gp/new/sketch.py","/root/gp/new/portrait.json",out,str(W),str(H),"2","pt"],env=dict(__import__("os").environ,SPP=SP,NOISE=".15",J="2"))
