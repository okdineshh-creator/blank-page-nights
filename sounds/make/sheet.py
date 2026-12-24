"""Pictures of sounds: loudness line and spectrogram, many on one sheet. sheet.py out.png name name ..."""
import sys, glob, os
import numpy as np
from PIL import Image, ImageDraw
SR=44100
def spec(x,w,h):
    n=1024; hop=max(1,(len(x))//w)
    x=np.concatenate([np.zeros(n//2),x,np.zeros(n)])
    win=np.hanning(n)
    cols=[]
    for c in range(w):
        s=x[c*hop:c*hop+n]
        if len(s)<n: s=np.concatenate([s,np.zeros(n-len(s))])
        cols.append(np.abs(np.fft.rfft(s*win)))
    S=np.array(cols).T
    f=np.geomspace(50,16000,h+1); b=f/SR*n
    out=np.zeros((h,w))
    for i in range(h):
        a,z=b[i],b[i+1]
        if z-a<1: out[i]=np.array([np.interp((a+z)/2,np.arange(S.shape[0]),S[:,c]) for c in range(w)])
        else: out[i]=S[int(a):max(int(a)+1,int(z)+1)].mean(0)
    d=20*np.log10(out+1e-5)
    return np.clip((d+38)/62,0,1)[::-1]
def color(v):
    a=np.array([[8,8,24],[60,20,110],[190,40,90],[250,150,40],[255,250,200]],float)
    i=np.clip(v*4,0,3.999); k=i.astype(int); f=(i-k)[...,None]
    return (a[k]*(1-f)+a[k+1]*f).astype(np.uint8)
def main(out,names):
    W,H=150,84; per=8
    cells=[]
    for n in names:
        for p in sorted(glob.glob(f"out/takes/{n}.[0-9].npy"))[:1]:
            x=np.load(p); im=Image.fromarray(color(spec(x,W,H)))
            env=Image.new("RGB",(W,22),(20,20,20)); d=ImageDraw.Draw(env); k=max(1,len(x)//W)
            for c in range(W):
                a=np.abs(x[c*k:(c+1)*k]).max() if len(x[c*k:(c+1)*k]) else 0
                d.line([(c,11-a*11),(c,11+a*11)],fill=(120,220,255))
            cell=Image.new("RGB",(W+4,H+22+14),(0,0,0)); cell.paste(im,(2,12)); cell.paste(env,(2,12+H))
            ImageDraw.Draw(cell).text((3,0),f"{n} {len(x)/SR:.2f}s",fill=(255,255,255)); cells.append(cell)
    rows=(len(cells)+per-1)//per
    S=Image.new("RGB",(per*(W+4),rows*(H+36)))
    for i,c in enumerate(cells): S.paste(c,((i%per)*(W+4),(i//per)*(H+36)))
    S.save(out)
main(sys.argv[1],sys.argv[2:])
