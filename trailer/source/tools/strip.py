# strip.py out.jpg cols width folder[:step[:from[:to]]] ...  : a sheet of finished pictures
import sys,glob,os
from PIL import Image, ImageDraw
out,cols,w=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); L=[]
for a in sys.argv[4:]:
    p=a.split(':'); d='/home/claude/trailer/out/final/'+p[0]; f=sorted(glob.glob(d+'/*.jpg')); st=int(p[1]) if len(p)>1 else 1; lo=int(p[2]) if len(p)>2 else 0; hi=int(p[3]) if len(p)>3 else 9999
    L+=[x for x in f if lo<=int(os.path.basename(x)[:4])<hi][::st]
h=round(w*9/16); o=Image.new('RGB',(w*cols,h*((len(L)+cols-1)//cols)))
for i,x in enumerate(L):
    im=Image.open(x); im.draft('RGB',(w,h)); im=im.resize((w,h)); ImageDraw.Draw(im).text((4,3),x.split('/')[-2]+' '+x.split('/')[-1][:4],fill=(255,240,0)); o.paste(im,(i%cols*w,i//cols*h))
o.save(out,quality=86); print(len(L))
