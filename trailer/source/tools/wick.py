"""Snuffwick's eye as a round eye: the ember is the pupil, the ribs of the snuffer are the iris, a pale rim around it (the pointed hood of the first drawing read badly when it was seen for only a fifth of a second)."""
import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from cutlib import *
os.makedirs(F+'/eye_wick',exist_ok=True); CX,CY,R=960,520,190
y,x=np.mgrid[0:H,0:W].astype(np.float32)
for n in range(57,77):
    i=picture('eye_snuffwick',max(66,n)); open_=1.0 if (n<61 or n>65) else {61:.05,62:.22,63:.62,64:.95,65:1.06}[n]
    a=i[CY-124:CY+124,CX-124:CX+124]; a=cv2.resize(a,(2*R,2*R),interpolation=cv2.INTER_CUBIC) # closer on the ember
    o=np.zeros((H,W,3),np.uint8); o[CY-R:CY+R,CX-R:CX+R]=a
    rx,ry=R*1.0,R*.94*open_; d=np.sqrt(((x-CX)/rx)**2+((y-CY)/max(3,ry))**2); m=np.clip((1-d)*rx/3,0,1); o=cv2.multiply(o,cv2.merge([(m*255).astype(np.uint8)]*3),scale=1/255.)
    lid=lambda e:(int(rx+e),int(max(3,ry)+e*min(1,open_+.15)))
    cv2.ellipse(o,(CX,CY),lid(16),0,0,360,(150,146,150),30,cv2.LINE_AA); cv2.ellipse(o,(CX,CY),lid(34),0,0,360,(88,84,88),10,cv2.LINE_AA)
    for j in range(16): # lashes like burnt wicks
        t=2*math.pi*(j+.5)/16; c,s=math.cos(t),math.sin(t); l=26+18*((j*7)%3); p=(CX+c*(rx+36),CY+s*(max(3,ry)+36*min(1,open_+.15))); q=(p[0]+c*l,p[1]+s*l*open_); cv2.line(o,(int(p[0]),int(p[1])),(int(q[0]),int(q[1])),(214,210,214),5,cv2.LINE_AA)
    g=np.zeros((H//8,W//8,3),np.uint8); cv2.circle(g,(CX//8,CY//8),int(9*open_+1),(40,30,230),-1); g=cv2.resize(cv2.GaussianBlur(g,(0,0),7),(W,H)); o=cv2.add(o,g)
    keep=i.copy(); cv2.circle(keep,(CX,CY),330,(0,0,0),-1); o=cv2.max(o,keep) # the small eyes around it stay
    cv2.imwrite(f'{F}/eye_wick/{n:04d}.jpg',o,[cv2.IMWRITE_JPEG_QUALITY,95])
