"""flicker.py film.mp4 : looks for flashes the way broadcasters do (more than 3 per second, brightness jumps of 10 % and more on a quarter of the picture), and says where"""
import subprocess,sys,numpy as np
w,h=64,36; p=subprocess.run(['ffmpeg','-loglevel','error','-i',sys.argv[1],'-vf',f'scale={w}:{h}:flags=area','-pix_fmt','rgb24','-f','rawvideo','-'],capture_output=True).stdout
v=np.frombuffer(p,np.uint8).reshape(-1,h,w,3).astype(np.float32)/255; lin=np.where(v<=.04045,v/12.92,((v+.055)/1.055)**2.4); L=lin@np.array([.2126,.7152,.0722],np.float32); n=len(L)
# every cell keeps the last extreme; a change of .1 or more against it (darker side below .8) counts as one transition
up=np.zeros((n,h,w),bool); dn=up.copy(); lo=L[0].copy(); hi=L[0].copy(); d=np.zeros((h,w),int)
for k in range(1,n):
    x=L[k]; lo=np.minimum(lo,x); hi=np.maximum(hi,x)
    u=(x-lo>=.1)&(lo<.8)&(d!=1); a=(hi-x>=.1)&(x<.8)&(d!=-1); up[k]=u; dn[k]=a
    d[u]=1; d[a]=-1; hi[u]=x[u]; lo[u]=x[u]; lo[a]=x[a]; hi[a]=x[a]; m=d==1; lo[m&(x>=hi)]=x[m&(x>=hi)]; m=d==-1; hi[m&(x<=lo)]=x[m&(x<=lo)]
U=up.mean((1,2))>=.25; D=dn.mean((1,2))>=.25; T=[(k,1 if U[k] else -1) for k in range(n) if U[k] or D[k]]
# a flash = a pair of opposite transitions; count pairs in every window of 30 pictures
bad=[]
for k in range(n):
    s=[t for t in T if k<=t[0]<k+30]; c=0; last=0
    for _,q in s:
        if q!=last: c+=1; last=q
    if c/2>3: bad.append((k,c/2))
print(n,'pictures;',len(T),'large jumps in brightness; seconds with more than 3 flashes:')
i=0
while i<len(bad):
    j=i
    while j+1<len(bad) and bad[j+1][0]<=bad[j][0]+1: j+=1
    print(f'   pictures {bad[i][0]}-{bad[j][0]+29}: up to {max(b for _,b in bad[i:j+1])} flashes a second'); i=j+1
print(' '.join(f'{k}{"+" if q>0 else "-"}' for k,q in T))
