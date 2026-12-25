"""Three pictures sequences that are put together from finished pieces: all ten eyes at once, and the title over our castle at night whose moon opens its eye."""
import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from cutlib import *
from devils import embers, warp
import random
E10='deadweight halfpast strikethrough quillflock bottomwell rimejaw snuffwick blockquote proofglare lastword'.split()
def eye(id,n,cut=(430,330)): # only the great eye, with soft edges, on black
    i=picture('eye_'+('wick' if id=='snuffwick' else id),n); cx,cy=(950,510); a,b=cut; c=i[max(0,cy-b):cy+b,max(0,cx-a):cx+a]; h,w=c.shape[:2]
    if (w,h) not in MASK: y,x=np.mgrid[0:h,0:w].astype(np.float32); r=np.sqrt(((x-w/2)/(w/2))**2+((y-h/2)/(h/2))**2); m=np.clip((1-r)/.18,0,1); MASK[(w,h)]=cv2.merge([(m*255).astype(np.uint8)]*3)
    return cv2.multiply(c,MASK[(w,h)],scale=1/255.)
MASK={}
SPOT={}
for j,id in enumerate(E10[1:]): a=math.radians(-90+20+40*j); SPOT[id]=(960+735*math.cos(a),540+392*math.sin(a),.60+.07*math.sin(j*2.1),(j*5)%4)
SPOT['deadweight']=(960,545,1.0,0)
def all_ten(k): # they are closed at picture 61 and open until 66
    o=np.zeros((H,W,3),np.uint8); z=1+.010*k
    for id in E10[1:]+['deadweight']:
        x,y,s,late=SPOT[id]; n=61+max(0,k-late); n=min(n,76)
        if k<=late: continue
        c=eye(id,n,(430,262) if id=='deadweight' else (430,330)); s*=z; h,w=int(c.shape[0]*s),int(c.shape[1]*s); c=cv2.resize(c,(w,h),interpolation=cv2.INTER_AREA if s<1 else cv2.INTER_CUBIC); x,y=960+(x-960)*z,540+(y-540)*z
        x0,y0=int(x-w/2),int(y-h/2); a0,b0=max(0,x0),max(0,y0); a1,b1=min(W,x0+w),min(H,y0+h)
        if a1>a0 and b1>b0: o[b0:b1,a0:a1]=cv2.max(o[b0:b1,a0:a1],c[b0-y0:b1-y0,a0-x0:a1-x0])
    return o
MOON=(1495,216) # in the empty night picture
def title(k,open_at=62):
    b=cv2.imread(F+'/bgnd2/0000.jpg'); z=1.02+.0009*k; dx,dy=0,18
    if k>=open_at: # the moon goes out and an eye looks at us
        b=b.copy(); cv2.circle(b,MOON,74,(46,30,26),-1,cv2.LINE_AA); q=min(76,61+(k-open_at)); e=eye('quillflock',q,(560,430)); s=.34*(1+.012*(k-open_at)); e=cv2.resize(e,None,fx=s,fy=s,interpolation=cv2.INTER_AREA); h,w=e.shape[:2]; x0,y0=MOON[0]-int(w/2),MOON[1]-int(h/2)
        ya,xa=max(0,y0),max(0,x0); r=b[ya:y0+h,xa:x0+w]; r[:]=cv2.max(r,e[ya-y0:,xa-x0:][:r.shape[0],:r.shape[1]])
    o=cv2.LUT(b,np.clip(np.arange(256)*1.06,0,255).astype(np.uint8)); o=warp(o,z,dx,dy); return embers(o,k+40,1,21)
if __name__=='__main__':
    os.makedirs(F+'/ten',exist_ok=True); os.makedirs(F+'/night',exist_ok=True); from concurrent.futures import ProcessPoolExecutor
    def one(a): f,k=a; o=(all_ten if f=='ten' else title)(k); cv2.imwrite(f'{F}/{f}/{k:04d}.jpg',o,[cv2.IMWRITE_JPEG_QUALITY,95])
    J=[('ten',k) for k in range(26)]+[('night',k) for k in range(80)]
    if len(sys.argv)>1: J=[(a.split(':')[0],int(a.split(':')[1])) for a in sys.argv[1:]]
    with ProcessPoolExecutor(2) as ex: list(ex.map(one,J))
    print(len(J))
