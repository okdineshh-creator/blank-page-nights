"""Transitions between two pictures A and B, e = 0..1. Every change of scene of the trailer has its own."""
import cv2,numpy as np
W,H=1920,1080
_g={}
def grid():
    if 'd' not in _g:
        y,x=np.mgrid[0:H,0:W].astype(np.float32); _g['x']=x-W/2; _g['y']=y-H/2; _g['d']=np.sqrt(_g['x']**2+_g['y']**2)
        r=np.random.RandomState(4); n=np.zeros((H,W),np.float32)
        for s,a in ((5,1.0),(11,.6),(26,.34),(70,.18),(190,.1)): n+=a*cv2.resize(r.rand(s*9//16+2,s+2).astype(np.float32),(W,H),interpolation=cv2.INTER_CUBIC)
        _g['n']=(n-n.min())/(n.max()-n.min())
    return _g
def zoom(i,z,cx=.5,cy=.5,rot=0):
    M=cv2.getRotationMatrix2D((W*cx,H*cy),rot,z); return cv2.warpAffine(i,M,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101)
def rays(i,z0,z1,cx=.5,cy=.5,rot=0,n=9):
    "blur along the way of a zoom (and turn)"
    s=cv2.resize(i,(W//2,H//2),interpolation=cv2.INTER_AREA); o=np.zeros((H//2,W//2,3),np.float32)
    for k in range(n):
        q=k/(n-1); M=cv2.getRotationMatrix2D((W*cx/2,H*cy/2),rot*q,z0+(z1-z0)*q); o+=cv2.warpAffine(s,M,(W//2,H//2),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101)
    return cv2.resize((o/n).astype(np.uint8),(W,H),interpolation=cv2.INTER_LINEAR)
def light(o,a,c=(190,225,255)): return cv2.addWeighted(o,1-a,np.full_like(o,c),a,0) if a>0 else o
def mix(kind,A,B,e,o):
    g=grid(); cx,cy=o.get('at',(.5,.5))
    if kind=='dive': # the camera falls into the picture and comes out in the next one
        if e<.5: q=e*2; return light(rays(A,1+3.2*q**2.2,1+3.2*(q+.16)**2.2,cx,cy),.75*q**4)
        q=(e-.5)*2; return light(rays(B,1+1.5*(1-q)**3,1+1.5*max(0,1-q-.2)**3),.75*(1-q)**4)
    if kind=='burn': # A is a sheet of paper and burns away from the middle
        f=.62*g['n']+.5*g['d']/1100; t=-.08+1.3*e; k=f-t; r=B.astype(np.float32); a=A.astype(np.float32)
        char=np.clip((k-.02)/.13,0,1)[...,None]; a=a*char**1.3; edge=np.exp(-((k-.012)/.016)**2)[...,None]; glow=np.exp(-np.abs(k)/.055)[...,None]
        out=np.where((k<0)[...,None],r,a)+edge*np.array([120,220,255],np.float32)*1.5+glow*np.array([10,80,220],np.float32)*.75; return np.clip(out,0,255).astype(np.uint8)
    if kind=='ring': # a shock wave carries B outwards and bends the air on its edge
        q=e**1.25*1.18*1105; w=95; b=np.exp(-((g['d']-q)/w)**2).astype(np.float32); d=np.maximum(g['d'],1); m=1-.34*b*np.minimum(1,d/300)
        mx,my=g['x']*m+W/2,g['y']*m+H/2; a=cv2.remap(A,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101); z=zoom(B,1.35-.35*e); z=cv2.remap(z,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101)
        out=np.where((g['d']<q)[...,None],z,a).astype(np.float32); rim=np.exp(-((g['d']-q)/16)**2)[...,None]; return np.clip(out+rim*np.array([255,235,225],np.float32)*1.1+b[...,None]*np.array([90,50,60],np.float32)*.7,0,255).astype(np.uint8)
    if kind=='shatter': # A is glass and bursts towards the camera
        if 's' not in g:
            r=np.random.RandomState(9); s=cv2.Subdiv2D((-400,-400,W+800,H+800)); a=r.rand(54)*6.283; q=1100*r.rand(54)**.75+30
            for u,v in zip(a,q): s.insert((float(np.clip(W*cx+np.cos(u)*q[0]*0+np.cos(u)*v,-380,W+380)),float(np.clip(H*cy+np.sin(u)*v*.7,-380,H+380))))
            g['s']=[(p.astype(np.float32),r.rand(4)) for p in s.getVoronoiFacetList([])[0]]
        out=zoom(B,1.25-.25*e); 
        for p,r in g['s']:
            c=p.mean(0); v=c-np.array([W*cx,H*cy]); far=np.hypot(*v)/1100; t=max(0,e*1.35-.28*far)
            if t>1: continue
            M=cv2.getRotationMatrix2D((float(c[0]),float(c[1])),float((r[0]-.5)*150*t*t),1+1.1*t*t*(.5+r[1])); M[:,2]+=v*(1.5*t*t*(.6+r[2]))+np.array([0,260*t*t*t])
            q=cv2.transform(p[None],M)[0]; x0,y0=np.maximum(q.min(0).astype(int)-3,0); x1,y1=np.minimum(q.max(0).astype(int)+3,[W,H])
            if x1-x0<4 or y1-y0<4: continue
            M2=M.copy(); M2[:,2]-=[x0,y0]; s=cv2.warpAffine(A,M2,(int(x1-x0),int(y1-y0)),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101); m=np.zeros((y1-y0,x1-x0),np.uint8); cv2.fillPoly(m,[(q-[x0,y0]).astype(np.int32)],255,cv2.LINE_AA)
            s=cv2.convertScaleAbs(s,alpha=1,beta=int(70*t*(r[3]>.5))); cv2.polylines(s,[(q-[x0,y0]).astype(np.int32)],True,(255,250,235),3,cv2.LINE_AA); k=(m.astype(np.float32)/255*(1-max(0,t-.6)/.4))[...,None]; o2=out[y0:y1,x0:x1]; out[y0:y1,x0:x1]=(o2*(1-k)+s*k).astype(np.uint8)
        return out
    if kind in('whip','whipv'): # the camera is torn round, sideways or upwards
        s=e*e*(3-2*e); n=W if kind=='whip' else H; d=int(s*n)*o.get('way',1); b=int(n*.30*np.sin(np.pi*e))|1; ax=1 if kind=='whip' else 0
        two=np.concatenate([A,B] if d>=0 else [B,A],ax); f=d if d>=0 else n+d; c=np.take(two,range(f,f+n),ax) if ax else two[f:f+n]
        return cv2.blur(cv2.blur(c,(b,1) if ax else (1,b)),(max(1,b//3)|1,1) if ax else (1,max(1,b//3)|1))
    if kind=='page': # the picture is a page of the book and is turned over
        s=e*e*(3-2*e); fx=int(W*(1.02-1.55*s)); w=int(min(W-fx,W*.75)*.62); out=B.copy()
        sh=np.clip(1-(np.arange(W)-fx)/420.,0,1)*(np.arange(W)>=fx)*.72; out=(out*(1-sh)[None,:,None]).astype(np.uint8)
        if fx>0: out[:,:fx]=A[:,:fx]
        if w>4:
            x=np.linspace(0,1,w); a=max(0,fx-w); col=np.array([206,228,240],np.float32); shade=(.42+.62*np.sin(np.pi*np.clip(x*1.04,0,1))**.7)[None,:,None]; strip=np.clip(col*shade,0,255)*np.ones((H,1,1)); 
            m=A[:,min(W-1,max(0,fx)):min(W,fx+w)] if fx<W and fx>=0 else None
            seg=strip[:,w-(fx-a):] if fx>a else None
            if seg is not None and seg.shape[1]>0:
                sl=np.clip(1-(a-np.arange(max(0,a-160),a))/160.,0,1)*.5; out[:,max(0,a-160):a]=(out[:,max(0,a-160):a]*(1-sl)[None,:,None]).astype(np.uint8); out[:,a:fx]=seg.astype(np.uint8); cv2.line(out,(a,0),(a,H),(150,190,215),3)
        return out
    if kind=='flare': # light swallows the picture and gives back the next one
        if e<.5: q=e*2; i=rays(A,1+.5*q*q,1+.5*(q+.2)**2,.5,.45); return light(cv2.convertScaleAbs(i,alpha=1+2.2*q*q),.85*q**2.5,(120,205,255))
        q=(e-.5)*2; i=rays(B,1.3-.3*q,1.3-.3*min(1,q+.2)); return light(cv2.convertScaleAbs(i,alpha=1+1.4*(1-q)**2),.85*(1-q)**2.5,(255,215,170))
    if kind=='spin': # the camera rolls over
        if e<.5: q=e*2; return rays(A,1+.7*q*q,1+.7*(q+.12)**2,rot=0,n=3) if q<.1 else zoom(rays(A,1+.7*q*q,1+.8*(q+.1)**2,rot=16*q),1,rot=70*q**2.2)
        q=(e-.5)*2; return zoom(rays(B,1+.8*(1-q)**2,1+.8*max(0,1-q-.12)**2,rot=16*(1-q)),1,rot=-70*(1-q)**2.2)
    raise SystemExit('unknown transition '+kind)
