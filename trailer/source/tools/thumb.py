"""thumb.py : key art + title = the thumbnail (1920x1080, under 3 MB) and the card for the end of the trailer"""
import cv2,numpy as np,os
art=cv2.imread('out/logo_final/art1920.jpg').astype(np.float32)
def over(o,p,dy=0):
    q=cv2.imread(p,-1).astype(np.float32); a=q[...,3:]/255
    if dy: M=np.float32([[1,0,0],[0,1,dy]]); q=cv2.warpAffine(q,M,(1920,1080)); a=q[...,3:]/255
    return o*(1-a)+q[...,:3]*a
# a soft darker corner so that the title stands clear of the sky even when the picture is tiny
y,x=np.mgrid[0:1080,0:1920].astype(np.float32); dark=np.exp(-(((x-380)/720)**2+((y-220)/330)**2))[...,None]; art*=1-.34*dark
t=over(art,'out/logo_final/title.png'); cv2.imwrite('out/logo_final/thumbnail.png',t.clip(0,255).astype(np.uint8))
if os.path.getsize('out/logo_final/thumbnail.png')>3*10**6: cv2.imwrite('out/logo_final/thumbnail.jpg',t.clip(0,255).astype(np.uint8),[cv2.IMWRITE_JPEG_QUALITY,95])
e=over(t*(1-.5*np.clip((y-800)/200,0,1)[...,None]),'out/logo_final/play.png'); cv2.imwrite('out/logo_final/end.png',e.clip(0,255).astype(np.uint8))
# how it looks small, as on a phone
s=t.clip(0,255).astype(np.uint8); c=np.zeros((360,1280,3),np.uint8); c[:360,:640]=cv2.resize(s,(640,360),interpolation=cv2.INTER_AREA); c[20:20+144,660:660+256]=cv2.resize(s,(256,144),interpolation=cv2.INTER_AREA); c[200:200+90,660:660+160]=cv2.resize(s,(160,90),interpolation=cv2.INTER_AREA)
c2=cv2.resize(e.clip(0,255).astype(np.uint8),(360,202),interpolation=cv2.INTER_AREA); c[20:222,920:1280]=c2
cv2.imwrite('out/chk/thumb_small.jpg',c); cv2.imwrite('out/chk/thumb.jpg',cv2.resize(s,(1280,720),interpolation=cv2.INTER_AREA))
print({f:os.path.getsize('out/logo_final/'+f) for f in os.listdir('out/logo_final') if f.startswith(('thumb','end'))})
