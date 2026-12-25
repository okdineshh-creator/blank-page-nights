import sys
from PIL import Image
out=sys.argv[1]; ims=[Image.open(p).convert('RGB') for p in sys.argv[2:]]
W=max(i.width for i in ims)
ims=[i if i.width==W else i.resize((W,round(i.height*W/i.width))) for i in ims]
o=Image.new('RGB',(W,sum(i.height for i in ims))); y=0
for i in ims: o.paste(i,(0,y)); y+=i.height
if max(o.size)>2000:
    k=2000/max(o.size); o=o.resize((round(o.width*k),round(o.height*k)))
o.save(out,quality=88); print(o.size)
