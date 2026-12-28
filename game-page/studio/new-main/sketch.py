# composition sketches: whole scenes, several side by side.  sketch.py scenes.json out.jpg W H cols prefix
import json,sys,subprocess,os
from concurrent.futures import ThreadPoolExecutor
G=os.path.expanduser("~/gp"); JOBS=json.load(open(sys.argv[1])); out=sys.argv[2]; W,H=int(sys.argv[3]),int(sys.argv[4]); cols=int(sys.argv[5]); pre=sys.argv[6]
SPP=os.environ.get("SPP","8"); NOISE=os.environ.get("NOISE",".2"); J=int(os.environ.get("J","4"))
def run(a):
    i,j=a; q=f"{pre}_{i}"; j.setdefault("size",[W,H]); j.setdefault("area","chimewick"); j.setdefault("turn",300); j.setdefault("fx",[])
    json.dump(j,open(f"{G}/specs/{q}.json","w"))
    p=subprocess.run([G+"/pose.sh",q],capture_output=True,text=True); log=p.stdout+p.stderr
    bad=[l for l in log.splitlines() if "error" in l.lower()]
    if p.returncode or bad: print(q,"POSE",(log[-600:] if p.returncode else bad[:3]))
    for c in (["/tmp/bl/venv/bin/python",G+"/cyc.py",q,f"/tmp/bl/{q}.exr",str(W),str(H),SPP,"noise="+NOISE,"threads="+str(max(1,4//J))],["/tmp/bl/venv/bin/python",G+("/new/finish.py" if "finish" in j else "/grade.py"),q,f"/tmp/bl/{q}.exr",f"{G}/new/sk/{q}.png"]):
        p=subprocess.run(c,capture_output=True,text=True)
        if p.returncode: return q,p.stderr[-500:]
    return q,"ok"," | ".join(l for l in log.splitlines() if l.startswith("head"))
with ThreadPoolExecutor(J) as ex:
    for r in ex.map(run,enumerate(JOBS)): print(*r,flush=True)
from PIL import Image,ImageDraw
s=Image.new("RGB",(W*cols,H*((len(JOBS)+cols-1)//cols))); d=ImageDraw.Draw(s)
for i,j in enumerate(JOBS):
    f=f"{G}/new/sk/{pre}_{i}.png"
    if os.path.exists(f): s.paste(Image.open(f).convert("RGB"),((i%cols)*W,(i//cols)*H)); d.text(((i%cols)*W+6,(i//cols)*H+4),f"{pre}{i} {j.get('name','')}",fill=(255,255,255))
s.save(out,quality=88); print(s.size)
