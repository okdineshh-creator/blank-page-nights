# a closer look at one part of a scene.  crop.py scenes.json out.jpg W x0 y0 x1 y1 cols [spp]
import json,sys,subprocess,os
from PIL import Image
J=json.load(open(sys.argv[1])); out=sys.argv[2]; W=int(sys.argv[3]); b=[float(v) for v in sys.argv[4:8]]; cols=int(sys.argv[8]); spp=sys.argv[9] if len(sys.argv)>9 else "10"; H=W*9//16
for j in J: j["render"]["border"]=b
json.dump(J,open("/root/gp/new/crop.json","w"))
subprocess.run(["/tmp/bl/venv/bin/python","/root/gp/new/sketch.py","/root/gp/new/crop.json","/tmp/bl/crop_all.png",str(W),str(H),"1","cr"],env=dict(os.environ,SPP=spp,NOISE=".15",J=str(min(4,len(J)))))
im=[Image.open(f"/root/gp/new/sk/cr_{i}.png").convert("RGB").crop((int(b[0]*W),int(b[1]*H),int(b[2]*W),int(b[3]*H))) for i in range(len(J))]
w,h=im[0].size; s=Image.new("RGB",(w*cols,h*((len(im)+cols-1)//cols)))
for i,m in enumerate(im): s.paste(m,((i%cols)*w,(i//cols)*h))
s.save(out,quality=90); print(s.size)
