"""Puts the person's own devils, cut out of their clip, in front of our castle at night. devils.py part [pictures "0,5,9"]  writes out/final/dw_<part>/0000.jpg"""
import sys; sys.path.insert(0,'/home/claude/trailer/tools'); sys.path.insert(0,'/home/claude/trailer/matte')
import cv2, numpy as np, os, math, random
from concurrent.futures import ProcessPoolExecutor
cv2.setNumThreads(1)
T='/home/claude/trailer'; S=T+'/matte/s'; F=T+'/out/final'; W,H=1920,1080
BG=dict(front=F+'/bgnd2/0000.jpg',left=F+'/bgnd2/0001.jpg',near=F+'/bgnd2/0002.jpg',dutch=F+'/bgnd2/0003.jpg',yard=F+'/bgnd2/0004.jpg')
PLAN=dict( # source picture for every picture of the film; pictures are held for two, as in drawn films
  face=dict(src=True,n=[5]*3+[k for k in range(5,16) for _ in (0,1)]+[15], zoom=(1.95,1.06,1), eye=(1018,255)),
  wings=dict(bg='near',n=[9,9,10,10]+[k for k in range(11,23) for _ in (0,1)]+[22]*4, zoom=(1.25,.80,9), push=-.0006, foot=1, bzoom=(1.62,1.18), bdy=(150,40), light={0:1,1:.8,2:.5,3:.25,13:.5,14:.8,15:.3}, red=1.0),
  clash=dict(bg='near',n=[k for k in range(9,26) for _ in (0,1)][:30], zoom=(1.75,1.40,4), push=.002, dx=60, dy=60, bzoom=(1.42,1.22), bdy=(120,90), bdx=(-60,40), light={0:1,1:.8,2:.4,16:.6,17:.9,18:.4}, red=1.0, rot=-3),
  fists=dict(bg='near',n=list(range(1,46)), zoom=(1.0,1.0,1), push=.0016, dy=0, bzoom=(1.5,1.62), light={0:.6,1:.3}, red=1.35, soft=7, burn=(25,34)),
)
def backs(p):
    """our town turned into the devil's night, once dark and once lit by lightning"""
    q=PLAN[p]; from comp import load,grade_hell
    b=load(BG[q['bg']]); l=(b/255*np.array([.3,.59,.11],np.float32)).sum(-1,keepdims=True)
    d=grade_hell(b,q['red']); y=np.mgrid[0:H,0:W][0].astype(np.float32)[...,None]/H
    lit=np.clip(d*.75+np.power(l,.62)*np.array([.80,.80,.98],np.float32)*(1.0-.35*y),0,1)
    d=(np.clip(d,0,1)*255).astype(np.uint8)[...,::-1]; lit=(lit*255).astype(np.uint8)[...,::-1]
    if q.get('soft'): d=cv2.GaussianBlur(d,(0,0),q['soft']); lit=cv2.GaussianBlur(lit,(0,0),q['soft'])
    return d.copy(),lit.copy()
G={}
def init(p): G['b']=None if PLAN[p].get('src') else backs(p)
DARK=np.interp(np.arange(256),[0,60,95,130,165,205,255],[0,14,36,92,152,212,255]).astype(np.uint8)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32); EDGE=np.clip(1.25-1.9*np.clip(np.sqrt(((xx/W-.5)*1.15)**2+((yy/H-.42)*.95)**2)-.18,0,1),0,1); EDGE=cv2.merge([(EDGE*255).astype(np.uint8)]*3)
def face(k): # so close that hardly any background is left: their own picture, only darker behind the head
    q=PLAN['face']; n=q['n'][k]; N=len(q['n']); u=k/(N-1); e=u*u*(3-2*u); z0,z1,_=q['zoom']; z=z0*(z1/z0)**e; s=H/1016*z; i=cv2.imread(f'{T}/matte/src/{n:04d}.jpg'); ex,ey=q['eye']
    ey=ey+(508-ey)*e; amp=2.5+5*u; sx,sy=amp*math.sin(k*2.6),amp*math.cos(k*3.3); M=np.float32([[s,0,W/2-ex*s+sx],[0,s,min(0,H*.46*(1-e)+H/2*e-ey*s)+sy*0]]); o=cv2.warpAffine(i,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
    if s>1.2: o=cv2.addWeighted(o,1.5,cv2.GaussianBlur(o,(0,0),1.6),-.5,0)
    hot=cv2.subtract(o[...,2],cv2.max(o[...,0],o[...,1])); hot3=cv2.merge([cv2.convertScaleAbs(hot,alpha=2.2)]*3); d=cv2.LUT(o,DARK); o=cv2.add(cv2.multiply(d,cv2.bitwise_not(hot3),scale=1/255.),cv2.multiply(o,hot3,scale=1/255.)); o=cv2.multiply(o,EDGE,scale=1/255.)
    chin=(.74-.13*e)*H; fall=np.clip((yy-chin)/(.17*H),0,1); fall=((1-.80*fall*fall*(3-2*fall))*255).astype(np.uint8); o=cv2.multiply(o,cv2.merge([fall]*3),scale=1/255.)
    return embers(o,k,1,9)
FEATHER=np.ones((1016,2036),np.float32); FEATHER*=np.clip(np.mgrid[0:1016,0:2036][0]/46.,0,1); fx=np.mgrid[0:1016,0:2036][1]; FEATHER*=np.clip(np.minimum(fx,2035-fx)/60.,0,1); FEATHER=cv2.merge([(FEATHER*255).astype(np.uint8)]*3)
def filled(m,c,p,n): # small holes inside the cut-out are given back their own picture
    h=cv2.threshold(m[...,0],200,255,cv2.THRESH_BINARY_INV)[1]; N,L,st,_=cv2.connectedComponentsWithStats(h,connectivity=4); hh,ww=h.shape; i=None
    for j in range(1,N):
        x,y,w,q,ar=st[j]
        if ar>90000 or x<=1 or y<=1 or x+w>=ww-1 or y+q>=hh-1: continue
        if i is None: i=cv2.imread(f'{T}/matte/src/{p}_{n:04d}.jpg')
        k=L==j; c[k]=i[k]; m[k]=255
    return m,c
CON=np.clip((np.arange(256)/255.-.5)*1.10+.49,0,1); CON=(CON*255+.5).astype(np.uint8)
def embers(o,k,front,seed=3):
    r=random.Random(seed+front); s=np.zeros((H//2,W//2,3),np.uint8); n=26 if front else 60
    for j in range(n):
        x0,y0,v,w,ph,z=r.random(),r.random(),.10+.22*r.random(),.02+.05*r.random(),r.random()*6.28,r.random()
        t=k/30; x=(x0+w*math.sin(t*1.7+ph)+.05*t*(1 if front else .4))%1.1-.05; y=(y0-v*t*(1.9 if front else .8))%1.1-.05
        rad=(1.4+3.2*z*z) if front else (.6+1.2*z); c=(30+40*z,60+70*z,255) if r.random()<.8 else (150,150,160); a=.45+.55*abs(math.sin(t*3+ph))
        cv2.circle(s,(int(x*W/2*8),int(y*H/2*8)),int(rad*8),tuple(int(u*a) for u in c),-1,cv2.LINE_AA,3)
    if front: s=cv2.GaussianBlur(s,(0,0),1.6)
    q=cv2.resize(s,(W//8,H//8),interpolation=cv2.INTER_AREA); q=cv2.GaussianBlur(q,(0,0),3)
    s=cv2.add(s,cv2.convertScaleAbs(cv2.resize(q,(W//2,H//2)),alpha=1.6)); return cv2.add(o,cv2.resize(s,(W,H)))
def warp(i,s,dx,dy,rot=0,rep=cv2.BORDER_REFLECT,fl=cv2.INTER_LINEAR):
    h,w=i.shape[:2]; M=cv2.getRotationMatrix2D((w/2,h/2),rot,s); M[0,2]+=W/2-w/2+dx; M[1,2]+=H/2-h/2+dy
    return cv2.warpAffine(i,M,(W,H),flags=fl,borderMode=rep)
def draw(a):
    p,k=a; q=PLAN[p]; n=q['n'][k]; N=len(q['n']); u=k/max(1,N-1)
    if q.get('src'): cv2.imwrite(f'{F}/dw_{p}/{k:04d}.jpg',face(k),[cv2.IMWRITE_JPEG_QUALITY,95]); return k
    z0,z1,zk=q['zoom']; e=1-(1-min(1,k/zk))**3; z=z0+(z1-z0)*e+q['push']*k; amp=16*.72**k; sx,sy=amp*math.sin(k*2.6+.6),amp*math.cos(k*3.3)
    b0,b1=q['bzoom']; e2=1-(1-u)**2; bz=b0+(b1-b0)*e2; D,L=G['b']; y0,y1=q.get('bdy',(0,0)); x0,x1=q.get('bdx',(0,0)); bx,by=sx*.5+x0+(x1-x0)*e2,sy*.5+y0+(y1-y0)*e2
    b=warp(D,bz,bx,by,q.get('rot',0)*u); f=q['light'].get(k,0)
    if f: b=cv2.addWeighted(b,1-f*.85,warp(L,bz,bx,by,q.get('rot',0)*u),f*.85,0)
    b=embers(b,k,0); s=H/1016*z; R=q.get('rot',0)*u
    R3=[cv2.imread(f'{S}/{p}/{x}_{n:04d}.png') for x in 'cag']; fl_=0
    if q.get('foot') or p=='clash':
        R3[1]=cv2.multiply(R3[1],FEATHER,scale=1/255.); R3[2]=cv2.multiply(R3[2],FEATHER,scale=1/255.)
    fl=cv2.INTER_CUBIC if s>1.15 else cv2.INTER_LINEAR
    fy=(1-z)*H/2 if q.get('foot') else 0
    c,m,g=[warp(i,s,q.get('dx',0)+sx,q.get('dy',0)+(sy if not fy else abs(sy))+fy,R,cv2.BORDER_REPLICATE,fl) for i in R3]
    c=cv2.LUT(c,CON); a1=m[...,0]; inner=cv2.multiply(cv2.subtract(np.uint8([255]),cv2.blur(a1,(19,19))),a1,scale=1/255.); inner=cv2.merge([inner]*3)
    soft=cv2.resize(cv2.GaussianBlur(cv2.resize(b,(W//8,H//8),interpolation=cv2.INTER_AREA),(0,0),4.5),(W,H))
    c=cv2.add(c,cv2.multiply(soft,inner,scale=(1.0+1.4*f)/255.)); m3=cv2.merge([a1]*3)
    o=cv2.add(cv2.multiply(b,cv2.bitwise_not(m3),scale=1/255.),cv2.multiply(c,m3,scale=1/255.)); o=cv2.add(o,g)
    if q.get('burn') and n>q['burn'][0]: # at the end the whole picture burns red, as it does in the clip itself
        t=min(1,(n-q['burn'][0])/(q['burn'][1]-q['burn'][0])); i=warp(cv2.imread(f'{T}/matte/src/{p}_{n:04d}.jpg'),s,q.get('dx',0)+sx,q.get('dy',0)+sy,R,cv2.BORDER_REPLICATE,fl); o=cv2.addWeighted(o,1-t,cv2.LUT(i,CON),t,0)
    o=embers(o,k,1); cv2.imwrite(f'{F}/dw_{p}/{k:04d}.jpg',o,[cv2.IMWRITE_JPEG_QUALITY,95]); return k
if __name__=='__main__':
    p=sys.argv[1]; os.makedirs(f'{F}/dw_{p}',exist_ok=True); L=[int(x) for x in sys.argv[2].split(',')] if len(sys.argv)>2 else list(range(len(PLAN[p]['n'])))
    with ProcessPoolExecutor(int(os.environ.get('JOBS',2)),initializer=init,initargs=(p,)) as ex: print(p,len(list(ex.map(draw,[(p,k) for k in L]))),'of',len(PLAN[p]['n']))
