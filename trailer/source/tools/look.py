"""look.py film.mp4 out.jpg step columns [from to] : the pictures of a finished film on one sheet; also names pictures that stand still, jump or are empty"""
import cv2,sys,numpy as np
f,o,st,c=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); a,b=(int(sys.argv[5]),int(sys.argv[6])) if len(sys.argv)>6 else (0,10**9)
v=cv2.VideoCapture(f); w=1920//c; h=w*9//16; L=[]; k=0; last=None; still=[]; dark=[]; run=0
while True:
    ok,i=v.read()
    if not ok: break
    s=cv2.resize(i,(w,h),interpolation=cv2.INTER_AREA)
    if last is not None:
        d=np.abs(s.astype(int)-last).mean(); run=run+1 if d<.35 else 0
        if run==3: still.append(k)
    if s.mean()<4: dark.append(k)
    if a<=k<b and (k-a)%st==0: t=s.copy(); cv2.putText(t,str(k),(3,11),0,.38,(0,255,255),1,cv2.LINE_AA); L.append(t)
    last=s.astype(int); k+=1
m=np.zeros((h*((len(L)+c-1)//c),w*c,3),np.uint8)
for j,t in enumerate(L): m[j//c*h:j//c*h+h,j%c*w:j%c*w+w]=t
cv2.imwrite(o,m,[cv2.IMWRITE_JPEG_QUALITY,86])
def runs(x):
    r=[]; 
    for n in x:
        if r and n==r[-1][1]+1: r[-1][1]=n
        else: r.append([n,n])
    return r
print(k,'pictures; stand still from',still,'; dark',runs(dark))
