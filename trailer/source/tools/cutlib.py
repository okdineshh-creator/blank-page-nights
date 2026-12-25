"""The cutting room: takes the drawn pictures, gives them one look, puts words over them and hands the film to ffmpeg."""
import cv2, numpy as np, os, json, math, subprocess, glob, functools
T='/home/claude/trailer'; F=T+'/out/final'; W,H=1920,1080
cv2.setNumThreads(1)
def curve(points):
    x=np.arange(256)/255.; p=np.array(points,float); y=np.interp(x,p[:,0],p[:,1]); k=np.ones(9)/9; y=np.convolve(np.pad(y,4,mode='edge'),k,'valid'); return (np.clip(y,0,1)*255+.5).astype(np.uint8)
def look_lut(gain=1.0,lift=0.0,warm=1.0):
    """darker, richer: a gentle S, blue in the shadows, gold in the lights"""
    base=[(0,.0+lift),(.10,.070+lift),(.25,.215),(.5,.485),(.75,.755),(.92,.925),(1,.985)]
    def ch(sh,hi):
        pts=[(a,min(1,max(0,(b*gain)+sh*(1-a)**3*.05*warm+hi*a*a*(1-a)*.16*warm))) for a,b in base]; return curve(pts)
    return np.stack([ch(1.0,-.18),ch(-.10,-.02),ch(.10,.16)],-1).reshape(256,1,3).copy() # b g r
LUTS={}
def lut(gain=1.0,lift=0.0,warm=1.0):
    k=(round(gain,3),round(lift,3),round(warm,3))
    if k not in LUTS: LUTS[k]=look_lut(*k)
    return LUTS[k]
def sat_matrix(s):
    r,g,b=.299,.587,.114; return np.array([[b+(1-b)*s,g*(1-s),r*(1-s)],[b*(1-s),g+(1-g)*s,r*(1-s)],[b*(1-s),g*(1-s),r+(1-r)*s]],np.float32)
_y,_x=np.mgrid[0:H,0:W].astype(np.float32); _r=np.sqrt(((_x/W-.5)*1.12)**2+((_y/H-.5)*1.0)**2)
VIG=cv2.merge([(np.clip(1.06-1.05*np.clip(_r-.26,0,1)**1.5*1.9,0,1)*255).astype(np.uint8)]*3)
_rng=np.random.default_rng(7); GR=[]
for i in range(6):
    n=cv2.GaussianBlur(_rng.normal(0,1,(H,W)).astype(np.float32),(0,0),.8); n=n/n.std()*3.0; GR.append((cv2.merge([np.clip(n,0,20).astype(np.uint8)]*3),cv2.merge([np.clip(-n,0,20).astype(np.uint8)]*3)))
def picture(shot,n):
    p=f'{F}/{shot}/{int(n):04d}.jpg'; i=cv2.imread(p)
    if i is None: # the nearest one that is there
        L=sorted(int(os.path.basename(x)[:4]) for x in glob.glob(f'{F}/{shot}/*.jpg'))
        if not L: return np.zeros((H,W,3),np.uint8)
        i=cv2.imread(f'{F}/{shot}/{min(L,key=lambda k:abs(k-n)):04d}.jpg')
    return i
def place(i,zoom=1.0,dx=0,dy=0,rot=0):
    h,w=i.shape[:2]
    if w==W and zoom==1 and not dx and not dy and not rot: return i
    s=W/w*zoom; M=cv2.getRotationMatrix2D((w/2,h/2),rot,s); M[0,2]+=W/2-w/2+dx; M[1,2]+=H/2-h/2+dy
    o=cv2.warpAffine(i,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
    if s>1.05: b=cv2.GaussianBlur(o,(0,0),1.2); o=cv2.addWeighted(o,1.45,b,-.45,0)
    return o
def bloom(i,amount=.5,floor=196):
    s=cv2.resize(i,(W//4,H//4),interpolation=cv2.INTER_AREA); s=cv2.subtract(s,(floor,floor,floor,0)); a=cv2.GaussianBlur(s,(0,0),5); t=cv2.resize(s,(W//16,H//16),interpolation=cv2.INTER_AREA); t=cv2.resize(cv2.GaussianBlur(t,(0,0),5),(W//4,H//4))
    return cv2.scaleAdd(cv2.resize(cv2.add(a,t),(W,H)).astype(np.uint8),0,i) if amount==0 else cv2.addWeighted(i,1,cv2.resize(cv2.add(a,t),(W,H)),amount*1.6,0)
def grade(i,n=0,gain=1.0,lift=0.0,sat=1.06,warm=1.0,glow=.38,vig=True,grain=True):
    o=cv2.LUT(i,lut(gain,lift,warm)); o=cv2.transform(o,sat_matrix(sat)); o=bloom(o,glow) if glow else o
    if vig: o=cv2.multiply(o,VIG,scale=1/255)
    if grain: a,b=GR[(n*5+n//3)%6]; o=cv2.subtract(cv2.add(o,a),b)
    return o
def impact(i,kind=0,level=None):
    """one picture as ink on paper: the way the game itself draws its greatest blows"""
    g=cv2.cvtColor(i,cv2.COLOR_BGR2GRAY); g=cv2.GaussianBlur(cv2.medianBlur(g,15),(0,0),2.2); t=level or int(np.percentile(g,50)); m=cv2.threshold(g,t,255,cv2.THRESH_BINARY)[1]
    e=cv2.convertScaleAbs(cv2.Laplacian(cv2.GaussianBlur(g,(0,0),1.5),cv2.CV_16S,ksize=5),alpha=.9); e=cv2.threshold(e,120,255,cv2.THRESH_BINARY)[1]
    if kind==0: o=cv2.bitwise_or(cv2.bitwise_and(m,cv2.bitwise_not(e)),cv2.bitwise_and(cv2.bitwise_not(m),e)); return cv2.merge([o,o,o])
    o=cv2.bitwise_not(m); o=cv2.bitwise_or(cv2.bitwise_and(o,cv2.bitwise_not(e)),cv2.bitwise_and(cv2.bitwise_not(o),e)); o=cv2.merge([o,o,o])
    if kind==2: o[...,0]=o[...,0]//12; o[...,1]=o[...,1]//10
    return o
@functools.lru_cache(400)
def word(id,k):
    m=json.load(open(f'{T}/words/{id}/meta.json')); k=min(k,m['frames']-1); p=cv2.imread(f'{T}/words/{id}/{k:04d}.png',cv2.IMREAD_UNCHANGED); return p,m['y']
def over(o,id,k,alpha=1.0,dy=0):
    p,y=word(id,k); y+=dy; a=p[...,3:]
    if alpha<1: a=(a*alpha).astype(np.uint8)
    h=p.shape[0]; r=o[y:y+h]; a3=cv2.merge([a[...,0]]*3) if a.ndim==3 else cv2.merge([a]*3)
    o[y:y+h]=cv2.add(cv2.multiply(p[...,:3],a3,scale=1/255),cv2.multiply(r,cv2.bitwise_not(a3),scale=1/255)); return o
def bars(o,k):
    "k = share of the height that is black at the top and at the bottom"
    b=int(H*k)
    if b>0: o[:b]=0; o[H-b:]=0
    return o
def flash(o,a,col=(255,255,255)): return cv2.addWeighted(o,1-a,np.full_like(o,col),a,0) if a>0 else o
def shake(k,size,decay=.8): # a kick that dies away
    a=size*decay**k; return a*math.sin(k*2.6+.6), a*math.cos(k*3.3)
class Film:
    def __init__(s,path,fps=30,crf=16): s.p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(fps),'-i','-','-c:v','libx264','-preset','medium','-crf',str(crf),'-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-vf','scale=out_color_matrix=bt709','-movflags','+faststart',path],stdin=subprocess.PIPE); s.n=0
    def put(s,o): s.p.stdin.write(cv2.cvtColor(o,cv2.COLOR_BGR2RGB).tobytes()); s.n+=1
    def close(s): s.p.stdin.close(); s.p.wait()
