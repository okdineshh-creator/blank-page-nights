import sys
from PIL import Image
import numpy as np
W=900;H=449
names=sys.argv[2:]
sheet=Image.new('RGB',(W*3,H*2*((len(names)+2)//3)))
for i,t in enumerate(names):
    c=np.asarray(Image.open(f't_{t}/c_0000.png').convert('RGB')).astype(float); a=np.asarray(Image.open(f't_{t}/a_0000.png').convert('L')).astype(float)[...,None]/255; g=np.asarray(Image.open(f't_{t}/g_0000.png').convert('RGB')).astype(float)
    b=np.zeros_like(c); b[...]=(20,110,70)
    o=np.clip(c*a+b*(1-a)+g,0,255).astype(np.uint8)
    sheet.paste(Image.fromarray(o).resize((W,H),Image.LANCZOS),((i%3)*W,(i//3)*2*H)); sheet.paste(Image.fromarray((a[...,0]*255).astype(np.uint8)).convert('RGB').resize((W,H),Image.LANCZOS),((i%3)*W,((i//3)*2+1)*H))
sheet.save(sys.argv[1],quality=88)
