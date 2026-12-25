import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from cutlib import *
from concurrent.futures import ProcessPoolExecutor
P=[] # every picture of the film: a function call that can be made in any order
def add(n,**k):
    for i in range(n): P.append(dict(k,i=i,n=n))
add(130,shot='hook',a=0,word=('forge_a_beast',14,96),bars=1)
add(4,shot='hook',a=130,ink=1)
add(14,shot='b_kilnjaw',a=10,kick=0,gain=1.05)
add(16,shot='b_duke',a=13,gain=1.0)
add(24,shot='u_duskwyrm',a=26,gain=1.25)
add(24,shot='u_duskwyrm',a=60,gain=1.25)
add(12,shot='forge',a=287,gain=1.0,sat=1.05); add(12,shot='forge',a=332,gain=1.0,sat=1.05); add(16,shot='forge',a=384,gain=1.0,sat=1.05)
add(14,black=1)
add(66,black=1,word=('devil',0,999))
add(5,black=1)
for id,n in (('deadweight',22),('halfpast',14),('strikethrough',11),('quillflock',9),('bottomwell',7)): add(n,shot='eye_'+id,a=57,plain=1)
add(20,black=1)
def draw(k):
    q=P[k]; i=q['i']
    if q.get('black'): o=np.zeros((H,W,3),np.uint8)
    else:
        s=q['shot']; g=picture(s,q['a']+i)
        if q.get('ink'): g=impact(place(g,1.0+.03*i),[1,0,2,0][i%4])
        elif q.get('plain'): g=place(g,1.0+.004*i); g=grade(g,k,gain=1.05,sat=1.1,warm=0,glow=.8)
        else: z=1.0+max(0,.05*(1-i/4)) if i<4 and s!='hook' else 1.0; dx,dy=shake(i,9) if s!='hook' else (0,0); g=grade(place(g,z+.012*(s!='hook'),dx,dy),k,gain=q.get('gain',1),sat=q.get('sat',1.06))
        o=g
    if q.get('bars'): o=bars(o,.075)
    w=q.get('word')
    if w and w[1]<=i<w[2]: o=over(o.copy(),w[0],i-w[1],min(1,(w[2]-i)/6))
    return o.tobytes() if False else cv2.imencode('.jpg',o,[cv2.IMWRITE_JPEG_QUALITY,97])[1]
if __name__=='__main__':
    out=sys.argv[1]
    if len(sys.argv)>2: # only a few stills
        L=[int(x) for x in sys.argv[2].split(',')]; c=4; s=np.zeros((270*((len(L)+c-1)//c),480*c,3),np.uint8)
        for j,k in enumerate(L): s[j//c*270:j//c*270+270,j%c*480:j%c*480+480]=cv2.resize(cv2.imdecode(draw(k),1),(480,270),interpolation=cv2.INTER_AREA)
        cv2.imwrite(out,s); print(len(P)); sys.exit()
    f=Film(out)
    with ProcessPoolExecutor(3) as ex:
        for j in ex.map(draw,range(len(P)),chunksize=6): f.put(cv2.imdecode(j,1))
    f.close(); print(f.n,'pictures',f.n/30,'s')
