"""Transitions between two pictures A and B, e = 0..1. Every change of scene of the trailer has its own."""
import cv2,numpy as np
W,H=1920,1080
_remap=cv2.remap
def remap(i,x,y,f,**k): return _remap(i,np.asarray(x,np.float32),np.asarray(y,np.float32),f,**k)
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
def light(o,a,c=(214,240,255)): return cv2.addWeighted(o,1-a,np.full_like(o,c),a,0) if a>0 else o
def _page():
    if 'p' not in _g:
        r=np.random.RandomState(21); t=np.zeros((H,700),np.uint8)
        for y in range(90,H-60,46):
            x=70; end=630-(r.randint(0,260) if r.rand()<.25 else 0)
            while x<end:
                n=r.randint(3,9)
                for _ in range(n): h=r.randint(6,20); cv2.line(t,(x,y-h//2),(x+r.randint(-3,4),y+h//2),255,2,cv2.LINE_AA); x+=9; cv2.line(t,(x-9,y+(h//2 if _%2 else -h//2)),(x,y+(-h//2 if _%2 else h//2)),200,1,cv2.LINE_AA)
                x+=18
        _g['p']=t.astype(np.float32)/255
    return _g['p']
def mix(kind,A,B,e,o):
    g=grid(); cx,cy=o.get('at',(.5,.5))
    if kind=='dive': # the camera falls into the picture and comes out in the next one
        if e<.5: q=e*2; return light(cv2.convertScaleAbs(rays(A,1+3.2*q**2.2,1+3.2*(q+.16)**2.2,cx,cy),alpha=1+1.5*q**3),.92*q**4)
        q=(e-.5)*2; return light(cv2.convertScaleAbs(rays(B,1+1.5*(1-q)**3,1+1.5*max(0,1-q-.2)**3),alpha=1+1.5*(1-q)**3),.92*(1-q)**4)
    if kind=='burn': # A is a sheet of paper and burns away from the middle
        f=.62*g['n']+.5*g['d']/1100; t=-.08+1.3*e; k=f-t; r=B.astype(np.float32); a=A.astype(np.float32)
        char=np.clip((k-.02)/.13,0,1)[...,None]; a=a*char**1.3; edge=np.exp(-((k-.012)/.016)**2)[...,None]; glow=np.exp(-np.abs(k)/.055)[...,None]
        out=np.where((k<0)[...,None],r,a)+edge*np.array([120,220,255],np.float32)*1.5+glow*np.array([10,80,220],np.float32)*.75; return np.clip(out,0,255).astype(np.uint8)
    if kind=='ring': # a shock wave carries B outwards and bends the air on its edge
        q=e**1.25*1.18*1105; w=95; b=np.exp(-((g['d']-q)/w)**2).astype(np.float32); d=np.maximum(g['d'],1); m=1-.34*b*np.minimum(1,d/300)
        mx,my=g['x']*m+W/2,g['y']*m+H/2; a=remap(A,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101); z=zoom(B,1.35-.35*e); z=remap(z,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101)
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
            x=np.linspace(0,1,w); a=max(0,fx-w); col=np.array([206,228,240],np.float32); shade=(.42+.62*np.sin(np.pi*np.clip(x*1.04,0,1))**.7)[None,:,None]; strip=np.clip(col*shade,0,255)*np.ones((H,1,1)); yy=np.arange(H); u=np.arcsin(np.clip(x*2-1,-1,1))/np.pi+.5; tx=_page(); q=tx[:,np.clip((u*699).astype(int),0,699)]; strip=strip*(1-.62*q[...,None]); 
            m=A[:,min(W-1,max(0,fx)):min(W,fx+w)] if fx<W and fx>=0 else None
            seg=strip[:,w-(fx-a):] if fx>a else None
            if seg is not None and seg.shape[1]>0:
                sl=np.clip(1-(a-np.arange(max(0,a-160),a))/160.,0,1)*.5; out[:,max(0,a-160):a]=(out[:,max(0,a-160):a]*(1-sl)[None,:,None]).astype(np.uint8); out[:,a:fx]=seg.astype(np.uint8); cv2.line(out,(a,0),(a,H),(150,190,215),3)
        return out
    if kind=='flare': # light swallows the picture and gives back the next one
        if e<.5: q=e*2; i=rays(A,1+.5*q*q,1+.5*(q+.2)**2,.5,.45); return light(cv2.convertScaleAbs(i,alpha=1+4.5*q*q),.66*q**3,(196,238,255))
        q=(e-.5)*2; i=rays(B,1.3-.3*q,1.3-.3*min(1,q+.2)); return light(cv2.convertScaleAbs(i,alpha=1+4.5*(1-q)**2),.66*(1-q)**3,(196,238,255))
    if kind=='spin': # the camera rolls over
        if e<.5: q=e*2; return rays(A,1+.7*q*q,1+.7*(q+.12)**2,rot=0,n=3) if q<.1 else zoom(rays(A,1+.7*q*q,1+.8*(q+.1)**2,rot=16*q),1,rot=70*q**2.2)
        q=(e-.5)*2; return zoom(rays(B,1+.8*(1-q)**2,1+.8*max(0,1-q-.12)**2,rot=16*(1-q)),1,rot=-70*(1-q)**2.2)
    if kind in('tear','bolt'): # the picture is torn in two halves: like paper (tear) or split by lightning (bolt)
        if kind not in g:
            r=np.random.RandomState(3 if kind=='tear' else 8); y=np.arange(H)
            if kind=='tear': j=np.interp(y,np.linspace(0,H,15),r.randn(15)*38)+np.interp(y,np.linspace(0,H,90),r.randn(90)*9)+W*(.60-.20*y/H)
            else: j=np.interp(y,np.linspace(0,H,11),np.where(np.arange(11)%2,1,-1)*(60+r.rand(11)*120))+W*.5+np.interp(y,np.linspace(0,H,60),r.randn(60)*7)
            g[kind]=(j.astype(np.float32),np.interp(y,np.linspace(0,H,120),8+r.rand(120)*18).astype(np.float32))
        j,w=g[kind]; x=np.arange(W,dtype=np.float32)[None]; out=zoom(B,1.18-.18*e); t=e**1.7
        if kind=='bolt':
            d=t*W*.62; q=np.abs(np.arange(W)[None]-j[:,None]); gap=q<d; L=np.roll(A,0,1); mx=np.where(np.arange(W)[None]<j[:,None],g['x']+W/2+d,g['x']+W/2-d).astype(np.float32); a=remap(A,mx,g['y']+H/2,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE)
            out=np.where(gap[...,None],out,a).astype(np.float32); s=np.abs(q-d); glow=(np.exp(-(s/7)**2)*1.5+np.exp(-s/60)*.55)[...,None]*(1-.6*e); return np.clip(out+glow*np.array([255,190,215],np.float32),0,255).astype(np.uint8)
        for side in(-1,1):
            m=np.clip((j[:,None]-x)*(-side)+.5,0,1); p=np.clip((j[:,None]-x)*(-side)+w[:,None],0,1); M=cv2.getRotationMatrix2D((W/2+side*W*.3,H*1.2),-side*9*t,1+.12*t); M[:,2]+=[side*t*W*.78,-60*t]
            a=cv2.warpAffine(A,M,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101); m=cv2.warpAffine(m,M,(W,H))[...,None]; p=cv2.warpAffine(p,M,(W,H)); sh=cv2.resize(cv2.GaussianBlur(cv2.resize(p,(W//4,H//4)),(0,0),9),(W,H))[...,None]
            out=out*(1-.6*sh); p=p[...,None]; out=out*(1-p)+np.array([222,232,238],np.float32)*(.8+.2*g['n'][...,None])*p; out=out*(1-m)+a*m
        return np.clip(out,0,255).astype(np.uint8)
    if kind=='melt': # heat haze, a rising edge of fire
        a=70*np.sin(np.pi*e); y=g['y']+H/2; x=g['x']+W/2; ph=e*9; n=g['n']; mx=x+a*np.sin(y/46+ph+n*7)*(.4+n); my=y+a*.9*np.cos(x/70-ph+n*9)*(.4+n); f=(y/H+(n-.5)*.75); t=1.25-1.6*e; k=t-f
        A=remap(A,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101); B=remap(B,x*.5+mx*.5,y*.5+my*.5,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101)
        out=np.where((k<0)[...,None],B,A).astype(np.float32); return np.clip(out+np.exp(-(k/.03)**2)[...,None]*np.array([90,210,255],np.float32)+np.exp(-np.abs(k)/.11)[...,None]*np.array([0,80,230],np.float32)*.8,0,255).astype(np.uint8)
    if kind=='twist': # a whirlwind takes the picture along
        q=1-abs(2*e-1); th=7.5*q**1.6*np.exp(-g['d']/430)*(1 if e<.5 else -1); c,s=np.cos(th),np.sin(th); z=1-.35*q; mx=((g['x']*c-g['y']*s)*z+W/2).astype(np.float32); my=((g['x']*s+g['y']*c)*z+H/2).astype(np.float32)
        R=lambda i:remap(i,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101)
        k=np.clip((e-.4)/.2,0,1); return cv2.addWeighted(R(A),1-k,R(B),k,18*q) if 0<k<1 else R(A if k<=0 else B)
    if kind=='wave': # the water runs down the picture, the next one stands behind it
        x=g['x']+W/2; y=g['y']+H/2; f=H*(-.18+1.42*e)+58*np.sin(x/175+e*5)+24*np.sin(x/57-e*11)+90*(g['n']-.5); k=y-f; amp=34*np.exp(-np.maximum(k,0)/260)*(k>0)+9; mx=x+amp*np.sin(y/21+e*14); my=y-amp*1.5*np.cos(x/33+e*8)-60*e
        a=remap(A,mx.astype(np.float32),my.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101).astype(np.float32)*.85+np.array([46,24,4],np.float32); out=np.where((k<0)[...,None],B,a); foam=(np.exp(-((k-5)/9)**2)+.7*np.exp(-((k-44-60*(g['n']-.5))/7)**2)*(g['n']>.45))[...,None]
        return np.clip(out+foam*np.array([250,240,215],np.float32),0,255).astype(np.uint8)
    if kind=='freeze': # frost grows from the edges over the picture
        if 'c' not in g:
            r=np.random.RandomState(5); h,w=H//3,W//3; m=np.full((h,w),255,np.uint8); p=np.stack([r.randint(0,w,260),r.randint(0,h,260)],1); m[p[:,1],p[:,0]]=0; d,l=cv2.distanceTransformWithLabels(m,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); r2=r.rand(l.max()+2).astype(np.float32)
            ed=cv2.morphologyEx(l.astype(np.float32),cv2.MORPH_GRADIENT,np.ones((2,2)))>0; g['c']=(cv2.resize(r2[l],(W,H),interpolation=cv2.INTER_NEAREST),cv2.GaussianBlur(cv2.resize(ed.astype(np.float32),(W,H)),(0,0),1.4))
        c,ed=g['c']; f=.34*c+.16*g['n']+.75*(1-g['d']/1101); t=-.02+1.32*e; k=f-t; out=np.where((k<0)[...,None],zoom(B,1.14-.14*e),A).astype(np.float32); near=np.exp(-np.abs(k)/.10)[...,None]
        return np.clip(out*(1-.35*near)+near*(np.array([150,105,60],np.float32)*(.35+c[...,None]*.75)+ed[...,None]*np.array([255,250,235],np.float32)*1.3),0,255).astype(np.uint8)
    if kind=='rush': # straight through: only speed
        cx,cy=o.get('at',(.5,.5))
        if e<.5: q=e*2; return rays(A,1+.9*q*q,1+1.0*(q+.18)**2,cx,cy)
        q=(e-.5)*2; return rays(B,1+.45*(1-q)**2,1+.45*max(0,1-q-.25)**2)
    if kind=='slice': # blades cut the picture into stripes
        th=np.deg2rad(24); u=g['x']*np.cos(th)+g['y']*np.sin(th); n=np.floor((u+1200)/300).astype(int); sd=np.where(n%2,1,-1); t=np.clip(e*1.35-.05*n,0,1.2)**2*1350*sd; mx=g['x']+W/2+t*np.sin(th); my=g['y']+H/2-t*np.cos(th)
        a=remap(A,mx.astype(np.float32),my.astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE); on=(mx>=0)&(mx<W)&(my>=0)&(my<H); out=np.where(on[...,None],a,zoom(B,1.2-.2*e)).astype(np.float32); ed=np.minimum((u+1200)%300,300-(u+1200)%300); return np.clip(out+(np.exp(-(ed/3.2)**2)*np.sin(np.pi*min(1,e*1.4))*1.2)[...,None]*np.array([255,240,225],np.float32),0,255).astype(np.uint8)
    if kind=='cape': # a cape sweeps past the lens
        x=g['x']+W/2; y=g['y']+H/2; s=e*.55+.45*e*e*(3-2*e); xf=W*(1.12-2.0*s)+70*np.sin(y/190+e*4)+22*np.sin(y/63-e*6); w=W*.80+90*np.sin(y/240-e*3); k=(x-xf)/w; fold=.5+.5*np.sin(k*21+y/310+1.2*np.sin(y/170+k*5)+e*5); fold=.26+.74*fold**1.5; fold*=.75+.35*np.sin(np.pi*np.clip(k,0,1))
        col=np.array([34,15,104],np.float32); c=fold[...,None]*col+np.maximum(fold-.86,0)[...,None]*np.array([90,80,170],np.float32)*1.1+14*(g['n'][...,None]-.5); hem=np.exp(-((k-.018)/.007)**2)+.8*np.exp(-((k-.982)/.007)**2); c=c+hem[...,None]*np.array([70,170,235],np.float32); c=cv2.blur(c.astype(np.float32),(41,1))
        out=np.where((k<0)[...,None],A,B).astype(np.float32); sh=(1-.55*np.exp(-np.maximum(-k,0)/.05)*(k<0)-.55*np.exp(-np.maximum(k-1,0)/.08)*(k>1))[...,None]; m=cv2.blur(((k>=0)&(k<=1)).astype(np.float32),(31,1))[...,None]; return np.clip(out*sh*(1-m)+c*m,0,255).astype(np.uint8)
    if kind=='eye': # the camera flies through the pupil, the next picture already stands in it
        px,py=o['at']; R0=o['r']; Z=1190/R0; z=Z**(e**1.25); s=e*e*(3-2*e); qx,qy=px+(W/2-px)*s,py+(H/2-py)*s; a=np.zeros((H//2,W//2,3),np.float32); half=cv2.resize(A,(W//2,H//2),interpolation=cv2.INTER_AREA) if z>2.5 else None
        if z<=2.5: M=np.float32([[z,0,qx-px*z],[0,z,qy-py*z]]); a=cv2.warpAffine(A,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT_101).astype(np.float32)
        else:
            for f in np.linspace(1,1.22,7): y=z*f; M=np.float32([[y,0,(qx-px*y)/2],[0,y,(qy-py*y)/2]]); a+=cv2.warpAffine(half,M,(W//2,H//2),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101)/7
            a=cv2.resize(a,(W,H))
        sc=z/Z; M=np.float32([[sc,0,qx-W/2*sc],[0,sc,qy-H/2*sc]]); b=cv2.warpAffine(B,M,(W,H),flags=cv2.INTER_AREA if sc<.5 else cv2.INTER_LINEAR).astype(np.float32); s2=max(sc,R0*z/500); M2=np.float32([[s2*4,0,qx-W/2*s2],[0,s2*4,qy-H/2*s2]]); bl=cv2.warpAffine(cv2.GaussianBlur(cv2.resize(B,(W//4,H//4),interpolation=cv2.INTER_AREA),(0,0),26),M2,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE).astype(np.float32)*.42; f=np.clip(np.minimum((W/2*sc-np.abs(g['x']+W/2-qx))/(420*sc),(H/2*sc-np.abs(g['y']+H/2-qy))/(150*sc)),0,1); f=(f*f*(3-2*f))[...,None]; b=bl*(1-f)+b*f; d=np.sqrt((g['x']+W/2-qx)**2+(g['y']+H/2-qy)**2); m=(np.clip((R0*z*.96-d)/max(2,.07*R0*z),0,1)*min(1,max(0,(e-.08)/.3)))[...,None]
        return np.clip(a*(1-m)+b*m,0,255).astype(np.uint8)
    if kind=='mirror': # the picture is a wall of mirrors, every one turns round
        n=9; w=W/n; x=g['x']+W/2; k=np.floor(x/w); u=(x-(k+.5)*w)/w; t=np.clip(e*1.7-.7*np.abs(k-(n-1)/2)/((n-1)/2),0,1); c=np.cos(np.pi*t); s=np.maximum(np.abs(c),.02); v=u/s; mx=(k+.5+np.clip(v,-.5,.5))*w; my=g['y']*(1+.10*np.sin(np.pi*t)*v*2*np.sign(c))+H/2
        a=remap(A,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101); b=remap(B,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101); out=np.where((c>0)[...,None],a,b).astype(np.float32); out=np.where((np.abs(v)>.5)[...,None],np.array([46,24,18],np.float32),out); gl=np.sin(np.pi*t)**6*(np.abs(v)<=.5); ed=np.exp(-((np.abs(v)-.5)*w*s/2.5)**2)*(t>0)*(t<1)
        return np.clip(out*(1-.25*np.sin(np.pi*t)[...,None])+(gl*110+ed*170)[...,None]*np.array([1.0,.96,.9],np.float32),0,255).astype(np.uint8)
    raise SystemExit('unknown transition '+kind)
