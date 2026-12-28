"""logo.py : the key art (guy, grimoire, beast) with a softened moon, grade and the title. Writes out/logo_final/{art.png,thumbnail.jpg,logo-end.png}"""
import cv2,numpy as np,subprocess,os,json
a=cv2.imread('out/logo_f/0000.jpg').astype(np.float32)/255; h,w=a.shape[:2]
b,g,r=a[...,0],a[...,1],a[...,2]
ref=np.median(a[560:620,1330:1390].reshape(-1,3),0); print('moon colour',ref.round(2))
m=(np.sqrt(((a-ref)**2).sum(-1))<.17).astype(np.uint8)
m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
n,lab,st,cen=cv2.connectedComponentsWithStats(m); big=max(range(1,n),key=lambda i:st[i,cv2.CC_STAT_AREA]); ys,xs=np.where(lab==big)
# the moon as a circle: centre from its upper half (the lower part hides behind the beast)
x0,x1,y0=st[big,0],st[big,0]+st[big,2],st[big,1]; R=(x1-x0)/2; cx,cy=(x0+x1)/2,y0+R
moon=cv2.GaussianBlur(cv2.dilate((m>0).astype(np.uint8)*255,np.ones((3,3),np.uint8)),(0,0),1.2).astype(np.float32)/255
yy,xx=np.mgrid[0:h,0:w].astype(np.float32); d=np.sqrt((xx-cx)**2+(yy-cy)**2)/R
rng=np.random.RandomState(7); tex=cv2.GaussianBlur(cv2.resize(rng.rand(26,46).astype(np.float32),(w,h),interpolation=cv2.INTER_CUBIC),(0,0),12); tex=(tex-tex.mean())/tex.std()
shade=np.clip(1.05-.40*np.clip(d,0,1)**3+.045*tex,0,1.1)
col=np.stack([np.full((h,w),ref[0]),np.full((h,w),ref[1]*.93),np.full((h,w),ref[2]*.9)],-1).astype(np.float32)*shade[...,None]
a=a*(1-moon[...,None])+col*moon[...,None]
# soft glow around it, only onto the dark sky
glow=np.exp(-np.maximum(d-1,0)*3.2)*(d>.98)*np.clip(1-(a.mean(-1)-.25)*3,0,1)
a=a+glow[...,None]*np.array([.34,.20,.11],np.float32)
# grade: warm highlights, deeper blacks, a little more colour, vignette
a=np.clip(a,0,1); l=(a@np.array([.11,.59,.30],np.float32))[...,None]; a=np.clip(l+(a-l)*1.14,0,1)
a=np.clip((a-.5)*1.10+.5,0,1)
small=cv2.resize(a,(w//4,h//4)); bl=cv2.GaussianBlur(np.clip(small-.72,0,1),(0,0),10); a=1-(1-a)*(1-np.clip(cv2.resize(bl,(w,h))*1.1,0,1))
v=1-.34*np.clip(((xx/w-.55)**2*1.2+(yy/h-.5)**2)*2.2,0,1); a*=v[...,None]
art=(np.clip(a,0,1)*255+.5).astype(np.uint8)
cv2.imwrite('out/logo_final/art.png',art)
cv2.imwrite('out/logo_final/art1920.jpg',cv2.resize(art,(1920,1080),interpolation=cv2.INTER_AREA),[cv2.IMWRITE_JPEG_QUALITY,97])
print('moon',int(cx),int(cy),int(R))
