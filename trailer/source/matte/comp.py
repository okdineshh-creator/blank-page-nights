import numpy as np, cv2, sys
W,H=1920,1080
def load(p): return cv2.imread(p)[...,::-1].astype(np.float32)
def grade_hell(bg, red=1.0):
    """our town at night, turned into the devil's night: colder, darker, with a red sky and mist from below"""
    b=bg/255.
    l=(b*[.3,.59,.11]).sum(-1,keepdims=True)
    warm=np.clip((b[...,:1]-b[...,2:]*1.05)*2.2,0,1)          # lit windows and lamps stay warm
    c=l+(b-l)*(.16+.9*warm)
    c=np.maximum(c,0)**1.12*np.array([.92,.94,1.04],np.float32)*.95
    y,x=np.mgrid[0:H,0:W].astype(np.float32); y/=H; x=(x/W-.5)*W/H
    sky=np.exp(-(((x)/.95)**2+((y-.42)/.40)**2))[...,None]
    far=np.clip((.62-y)/.62,0,1)[...,None]
    c=c+sky*far*np.array([.62,.03,.055],np.float32)*red*(.35+1.3*l)
    mist=np.exp(-((y-.74)/.16)**2)[...,None]
    c=c*(1-.38*mist)+mist*.38*np.array([.23,.17,.19],np.float32)
    return np.clip(c,0,1.4)
def put(bg, d, n, scale=1.0, dx=0, dy=0, gain=1.0):
    """bg 0..1 float, devil layers at n"""
    s=H/1016*scale; M=np.array([[s,0,W/2-1018*s+dx],[0,s,H/2-508*s+dy]],np.float32)
    L=lambda q: cv2.warpAffine(load(f'{d}/{q}_{n:04d}.png'),M,(W,H),flags=cv2.INTER_AREA if s<1 else cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
    c,a,g=L('c')/255,L('a')[...,:1]/255,L('g')/255
    # what stands in front of a lit sky gets a little of it on its edges
    soft=cv2.resize(cv2.GaussianBlur(cv2.resize(bg.astype(np.float32),(W//4,H//4),interpolation=cv2.INTER_AREA),(0,0),9),(W,H))
    inner=np.clip(1-cv2.blur(a[...,0],(17,17)),0,1)[...,None]*a
    c=(c-.5)*1.10+.49
    o=bg*(1-a)+(np.clip(c,0,1)+soft*inner*.9)*a+g*gain
    return o
def finish(o, seed=1):
    y,x=np.mgrid[0:H,0:W].astype(np.float32); r=((x/W-.5)**2*1.1+(y/H-.5)**2*1.2)
    o=o*(1-.75*r)[...,None]
    o=np.maximum(o,0); hi=np.clip(o-.72,0,1); small=cv2.resize(hi.astype(np.float32),(W//4,H//4),interpolation=cv2.INTER_AREA)
    gl=cv2.GaussianBlur(small,(0,0),5)+cv2.GaussianBlur(small,(0,0),16)*.8
    o=o+cv2.resize(gl,(W,H))*.55
    return (np.clip(o,0,1)*255).astype(np.uint8)
if __name__=='__main__':
    bg=grade_hell(load(sys.argv[1]))
    if len(sys.argv)>6: bg=cv2.GaussianBlur(bg.astype(np.float32),(0,0),float(sys.argv[6]))
    o=finish(put(bg,sys.argv[2],0,float(sys.argv[4]),0,float(sys.argv[5])))
    cv2.imwrite(sys.argv[3],o[...,::-1],[cv2.IMWRITE_JPEG_QUALITY,90])
