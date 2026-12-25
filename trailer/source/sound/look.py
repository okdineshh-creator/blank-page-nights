import sys; sys.path.insert(0,"/root/snd")
import numpy as np, math, json
from dsp import *
from trailermix import whole_loudness, true_peak
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
y=np.load(sys.argv[1]).astype(float); out=sys.argv[2]
SEC=[("hook",0,132),("wheel",132,207),("spells",207,315),("forge",315,467),("silence",467,492),("burst",492,546),("ultimates",546,806),("lands",806,914),("bosses",914,1009),("run",1009,1055),("train",1055,1089),("rebirth",1089,1110),("nothing",1110,1116),("wings1",1116,1140),("clans",1140,1187),("payoff",1187,1236),("dead",1236,1260),("words",1260,1326),("eyes",1332,1422),("ten",1422,1444),("face",1452,1476),("wings",1476,1512),("fists",1512,1544),("press",1544,1591),("title",1596,1656),("moon",1656,1680),("logo",1680,1764)]
B=(20,60,150,400,1500,5000,18000)
print("%-10s %6s %6s %6s | %s"%("part","LUFS","peak","phone"," ".join("%5d"%b for b in B[1:])))
for n,a,b in SEC:
    x=y[int(a/30*SR):int(b/30*SR)]; m=x.mean(1)
    f=np.fft.rfftfreq(len(m),1/SR); p=np.abs(np.fft.rfft(m))**2; tot=p.sum()+1e-12
    bb=[10*math.log10(p[(f>=c)&(f<d)].sum()/tot+1e-9) for c,d in zip(B,B[1:])]
    lu=-0.691+10*math.log10(sum((sosfilt(EAR,x[:,s])**2).mean() for s in range(2))+1e-12)
    ph=-0.691+10*math.log10(sum((sosfilt(EAR,phone(x[:,s]))**2).mean() for s in range(2))+1e-12)
    print("%-10s %6.1f %6.2f %6.1f | %s"%(n,lu,np.abs(x).max(),ph," ".join("%5.1f"%v for v in bb)))
print("whole %.1f LUFS, true peak %.2f dB"%(whole_loudness(y),20*math.log10(true_peak(y))))
fig,ax=plt.subplots(2,1,figsize=(26,9),height_ratios=[1,2.2],sharex=True)
m=y.mean(1); h=441; e=np.abs(m[:len(m)//h*h]).reshape(-1,h).max(1); t=np.arange(len(e))*h/SR
ax[0].fill_between(t,-e,e,color="#335"); ax[0].set_ylim(-1,1)
n=2048; hop=512; w=np.hanning(n); k=(len(m)-n)//hop; S=np.array([np.abs(np.fft.rfft(m[i*hop:i*hop+n]*w)) for i in range(k)]).T
f=np.fft.rfftfreq(n,1/SR); g=np.geomspace(30,16000,180); S=np.array([S[max(0,np.searchsorted(f,a)-1):np.searchsorted(f,b)+1].max(0) for a,b in zip(g,g[1:])])
ax[1].imshow(20*np.log10(S+1e-4),origin="lower",aspect="auto",extent=[0,len(m)/SR,0,len(g)-1],vmin=-45,vmax=42,cmap="magma")
ax[1].set_yticks([np.searchsorted(g,v) for v in (60,150,400,1000,3000,10000)]); ax[1].set_yticklabels(["60","150","400","1k","3k","10k"])
for c in json.load(open("/root/trailer/cues.json"))["cues"]:
    if c["kind"]=="blow":
        n_=c["n"]; n_=n_ if n_<1118 else n_+66 if n_<1170 else n_+72
        for a in ax: a.axvline(n_/30,color="#0f8",lw=.5,alpha=.6)
for n_,a,b in SEC: ax[0].text(a/30,0.86,n_,fontsize=8)
ax[1].set_xticks(range(0,60)); plt.tight_layout(); plt.savefig(out,dpi=70)
