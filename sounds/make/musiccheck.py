import glob, numpy as np, os, sys
from dsp import *
from PIL import Image, ImageDraw
import sheet_fn as S
names=sorted(glob.glob("out/music/*.npy"))+sorted(glob.glob("out/places/*.npy"))
print(f"{'':26}{'sub':>7}{'low':>7}{'mid':>7}{'high':>7}{'air':>7}  loud  crest  width")
cells=[]
for p in names:
    x=np.load(p); m=x.mean(1); n=len(m)
    P=np.abs(np.fft.rfft(m*1.0))**2; f=np.fft.rfftfreq(n,1/SR); T=P.sum()
    b=[10*np.log10(P[(f>=a)&(f<z)].sum()/T+1e-9) for a,z in ((0,60),(60,250),(250,2000),(2000,8000),(8000,22050))]
    s=(x[:,0]-x[:,1])/2
    w=np.sqrt((s**2).mean()/(m**2).mean())
    seam=np.abs(x[0]-x[-1]).max()
    rms=np.sqrt((m**2).mean())
    print(f"{os.path.basename(p)[:-4]:26}"+"".join(f"{v:7.1f}" for v in b)+f"  {20*np.log10(rms):5.1f} {20*np.log10(np.abs(x).max()/rms):5.1f}  {w:4.2f}  seam {seam:.3f}")
    im=Image.fromarray(S.color(S.spec(m,300,90))); c=Image.new("RGB",(304,104)); c.paste(im,(2,12)); ImageDraw.Draw(c).text((3,0),os.path.basename(p)[:-4],fill=(255,255,255)); cells.append(c)
per=4; rows=(len(cells)+per-1)//per; out=Image.new("RGB",(per*304,rows*104))
for i,c in enumerate(cells): out.paste(c,((i%per)*304,(i//per)*104))
out.save("out/musicsheet.png")
