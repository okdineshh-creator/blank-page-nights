"""The final film as one list (cut 3, 1458 pictures): long slow scenes, clean cuts, few transitions, cinema bars. 150 beats a minute at 30 pictures a second: 12 pictures are one beat, every blow falls on a beat or on a half beat.
python3 trailer2.py stills out.jpg 0,30,70-90 [columns]   a sheet of single pictures
python3 trailer2.py cues  out.txt                         picture number, what happens (for the sound), and the same as .json beside it
python3 trailer2.py film  out.mp4 [crf] [from to]         the film, silent
Every change of scene has its own transition: trans.py. The end card with the logo: card()."""
import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from cutlib import *
import trans
from concurrent.futures import ProcessPoolExecutor
ROOT='/home/claude/trailer/'; ICON='/mnt/project-files/game-page/ready-to-upload/icon.png'
if not os.path.exists(ICON): ICON=ROOT+'words/icon.png'
P=[]; C=[]; T=[] # P: every picture of the film as a small order; C: what happens when; T: transitions (from, to, cut, kind, options)
def r(a,b,s=1): return list(range(a,b+1,s))
def now(): return len(P)
def cue(kind,what,at=None,**k): C.append(((now() if at is None else at),kind,what,k))
def cut(shot,seq,name=None,hits=None,**k):
    """seq = the pictures of the shot in the order they are shown (twice the same = the blow stands still for a moment); hits = {picture: what happens}"""
    a=now(); cue('cut',name or shot); seen=set(); last=-99
    for i,n in enumerate(seq):
        q=dict(k,shot=shot,f=n,i=i,n=len(seq))
        if hits and n in hits:
            if n not in seen: cue('blow',hits[n]); seen.add(n); last=i
        q['since']=i-last; P.append(q)
    f=ROOT+f'shots/{shot}.cams.json' # where the view gets wider or narrower: the zoom sound
    if os.path.exists(f):
        c=json.load(open(f)); v=[c[min(int(n),len(c)-1)]['f'] for n in seq]; i=0
        while i<len(v)-1:
            s=np.sign(v[i+1]-v[i]); j=i+1
            while j<len(v)-1 and (v[j+1]-v[j])*s>=0: j+=1
            if s and abs(v[j]-v[i])>=11 and j-i>=4: cue('zoom',f'{shot}: the view goes from {v[i]:.0f} to {v[j]:.0f} degrees',a+i,end=a+j,way='out' if s>0 else 'in')
            i=j
    return a
def move(kind,before,after,what,way=None,**o): # stands before the cut it belongs to
    c=now(); T.append((c-before,c+after,c,kind,o)); cue('move',what,c-before,end=c+after-1,cut=c)
    if way: cue('zoom','transition: '+what,c-before,end=c+after-1,way=way)
def black(n,name='black'):
    cue('cut',name)
    for i in range(n): P.append(dict(black=1,i=i,n=n))
def word(id,text,start,length,dy=0,speed=1): # speed: how fast it is written
    cue('word',text,start)
    for j in range(length):
        if start+j<len(P): P[start+j].setdefault('words',[]).append((id,j,length,dy,speed))
def at(n): assert now()==n,(now(),'should be',n)
FADE=[] # dips to black: (cut picture, pictures out, pictures in)
def dip(o=6,i=6,sound=True):
    FADE.append((now(),o,i))
    if sound: cue('move','a slow dip to black',now()-o,end=now()+i-1,cut=now())
# ---------------------------------------------------------------- 1. the hook: slow motion, the bell falls
cut('hook',r(0,20)+r(22,68,2)+r(69,131),'hook, slow motion: the bell falls towards the player, the Duskwyrm spreads its wings',kick=0,drift=0); word('forge_a_beast','"Forge a Beast" is written, stays, fades',8,82,dy=-40); at(108)
cut('hook',[130,131,132,133],'four pictures of ink: white, black, red, black. The slow motion tears',ink=[1,0,2,0]); black(8,'black, a breath'); at(120)
# ---------------------------------------------------------------- 2. choose your grimoire: one long slow camera move
for j,(c,n) in enumerate((('c_03',24),('c_08',24),('c_09',24),('c_14',72))):
    if j==0: dip(0,8,False)
    cut('z_'+c,r(0,n-1),f'slow motion: grimoire {j+1} of 4 turns in the light, the camera glides around it',kick=0,drift=0)
word('choose','"Choose your grimoire"',128,100,dy=-40); at(264)
move('dive',6,6,'the camera falls into the book','in',at=(.5,.52))
cut('z_fire',r(0,47),'spell, slow motion: fire, the hand goes up',hits={24:'spell: fire strikes'},kick=0)
cut('z_storm',r(0,49)+[49],'spell, slow motion: lightning',hits={24:'spell: lightning strikes'},kick=0); word('cast','"Cast your magic"',270,70,dy=-40); at(363)
# ---------------------------------------------------------------- 3. forge your beast
move('burn',7,8,'the picture is paper and burns away with a glowing edge')
cut('forge',r(40,52),'forge: the emblem falls into the bowl',hits={43:'it sizzles'},sat=1.05); cut('forge',r(130,142),'forge: the next emblem',hits={130:'it sizzles',138:'the last one'},sat=1.05); cut('forge',r(236,249),'forge: the bellows',hits={241:'the bellows push'},sat=1.05)
word('forge','"Forge your beast"',369,56,dy=-40)
cut('forge',r(288,299),'forge: the hammer comes down',hits={293:'hammer blow'},sat=1.05); cut('forge',r(385,399)+[399],'forge: the last blow',hits={390:'the great hammer blow'},sat=1.05,calm=112); at(431)
F_=sorted(int(os.path.basename(x)[:4]) for x in glob.glob(F+'/forge/*.jpg')); L=[x for x in F_ if 424<=x<=501][:48]; cut('forge',[x for i,x in enumerate(L) if i%4!=3],'forge: it groans, the letters climb from F upwards',hits={441:'a groan and steam',475:'steam'},sat=1.05,calm=66)
cut('forge',r(534,563)[::5]+r(541,563)[-18:],'forge: the seams crack, light shoots out',hits={552:'a crack'},sat=1.05,calm=92); at(491)
cut('forge',[564,565,566,567,568,568,569,569,570,571,571,572,573,573,574,574,575,576,576,577,578,578,579,580,581],'forge: TOTAL SILENCE, everything stands still',sat=1.05); at(516)
# ---------------------------------------------------------------- 4. a devil breaks out of the forge
K=dict(sat=1.06,warm=.1,glow=.34,drift=0); cut('forge',r(582,584),'THE BURST: white light, then all colour is gone',hits={582:'THE BURST, the greatest blow of the first half'},sat=1.05)
cut('dead',r(11,19),'devil (Deadweight): a crack of white light stands in the dark hall',hits={11:'the crack tears open'},**K); cut('dead',r(24,35),'devil: claws reach through the crack and tear it apart',hits={24:'claws',30:'they pull'},push=(1.0,1.18,.5,.45),**K)
cut('dead',[36,37,38,44,45,46,47,48,49,50,51,52],'devil: two red eyes open in the dark',hits={44:'the red eyes open'},push=(1.18,1.62,.5,.30),**K); cue('zoom','slowly towards the red eyes',540,end=551,way='in')
cut('dead',[82]+r(82,92),'devil: it breaks out',hits={82:'it breaks out, stones fly'},push=(1.35,1.0,.5,.5),kick=1.2,**K); cue('zoom','thrown back from it',552,end=562,way='out')
cut('dead',r(98,103)+[round(104+j*.667,2) for j in range(21)]+[119,121,123],'devil: it stands in the hall, black wings, a red sun on its chest, it ROARS',hits={98:'it lands, the wings open',104:'THE ROAR'},push=(1.0,1.34,.5,.56),kick=1.3,**K); at(594)
# ---------------------------------------------------------------- 5. unleash it: three ultimates, plain cuts on the blow
cut('u_archdrake',[37,37]+r(37,48),'ultimate: Archfiend Drake (a sun of fire), it rises',push=(1.0,1.12,.5,.4)); cut('u_archdrake',r(57,60)+[61,61,62,62,63]+r(63,75)+[76,76,77,78],'Archfiend Drake: the sun falls',push=(1.2,1.0,.5,.7),hits={61:'ink: the sun hits the ground',76:'ink: it stands in the fire'},duo=((8,0,34),(70,196,255),0)); at(634)
cut('u_hollowstag',r(27,39),'ultimate: Hollow Stag (winter), it comes',push=(1.0,1.12,.5,.4)); cut('u_hollowstag',r(58,70)+[71]*3+r(72,80)+[80,80],'Hollow Stag: a crown of ice grows',push=(1.5,1.22,.46,.66),hits={71:'ink: the ice breaks'},duo=((84,34,12),(255,250,236),1)); at(674)
cut('u_colossus',[42]*4+r(42,52),'ultimate: Colossus (rock and lava), it stands up',push=(1.0,1.1,.5,.55)); cut('u_colossus',[60]+[61]*4+r(62,75)+[76,76]+r(77,80),'Colossus: both fists',push=(1.15,1.0,.42,.72),hits={61:'ink: both fists',76:'ink: once more'},duo=((0,0,0),(40,66,236),0))
word('unleash','"Unleash it"',600,74,dy=-40); at(714)
# ---------------------------------------------------------------- 6. six lands, twelve bosses, in slow motion
dip(7,7)
for j,(id,t) in enumerate((('paperwood','the paper forest'),('saltstair','the salt stair'),('mirrorwinter','the mirror winter, snow'))):
    cut('z_'+id,r(6,23)+[24,24,24]+r(25,39),f'land: {t}, slow motion, low flight over the road',hits={24:'the wave of enemies is struck',37:'the barrier bursts'},kick=0)
word('lands','"Six lands"',720,90,dy=-40); at(822)
w=now(); cut('z_kilnjaw',r(16,49)+[49,49],'boss: Kilnjaw swings its hammer at us, slow motion',hits={46:'the hammer fills the picture'},gain=1.05,kick=0); cut('z_frost',r(6,41),'boss: the frost queen under northern lights, slow motion',hits={36:'ice rings'},kick=0)
word('bosses','"Twelve bosses"',826,64,dy=-40); at(894)
# ---------------------------------------------------------------- 7. train, be reborn, together, and back to the bell
black(5); dip(8,0,False); at(899); dip(0,6)
cut('train',r(2,35),'Power Level Grinding: spells against the bell, golden shards fly into the player',hits={2:'the bell is struck',21:'the bell is struck, harder'}); word('train','"Train harder"',899,34,dy=-40); at(933)
cut('rebirth',r(0,50),'rebirth under the bell on the hill, slow motion, light rises around the player',hits={27:'REBIRTH: the light bursts'},kick=.3); word('reborn','"Be reborn"',942,42,dy=-40); at(984)
cut('clan',r(4,47),'four clans side by side with their beasts, slow heavy steps',hits={16:'a heavy step',40:'a heavy step'},kick=.2); cue('blow','cut to the front: a step',1008); word('friends','"Bring your friends"',988,40,dy=-40); at(1028)
cut('payoff',r(0,4)+[4]+r(5,46),'back to the hook: the bell lands beside the player',hits={4:'the bell crashes down',33:'the Duskwyrm bites, purple lightning',45:'the last bite'})
cut('payoff',[45,46,44,46],'four pictures of ink, then nothing',ink=[1,0,2,0]); at(1080)
# ---------------------------------------------------------------- 8. the devil heard you
black(12,'black, dead silence'); black(54,'black, words only'); word('devil','"The devil heard you" (whisper, breath)',1092,54,speed=1.4); black(6,'black'); at(1152)
for id,n,z in (('deadweight',18,1.62),('halfpast',12,1.7),('bottomwell',9,1.85),('rimejaw',9,1.9)): cut('eye_'+id,r(61,61+n-1),f'eye of {id} opens (faster and faster)',eye=z)
at(1200); cut('ten',r(0,21),'all ten eyes at once, everybody looks at you',eye=1.0,kick=1.0); black(8,'black, breath held'); at(1230)
cut('dw_face',r(0,23),'Deadweight: the face close, it grins, red light grows',dev=1,kick=1.1); cut('dw_wings',r(0,31)+[31],'Deadweight: the wings burst open in front of the castle',hits={0:'wings burst open'},dev=1,kick=1.3,push=(1.0,1.26,.5,.52))
cut('dw_wings',[31,30,31],'three pictures of ink',ink=[2,1,0]); at(1290)
cut('dw_fists',r(0,44),'two fists press against each other, everything turns red',dev=1,kick=.8); word('coming','"They are coming"',1290,45,dy=290)
cut('dw_fists',[44,43],'two pictures of ink, red and black',ink=[2,0]); black(7,'black, SILENCE before the largest blow'); at(1344)
# ---------------------------------------------------------------- 9. the logo
cue('cut','end card: the logo of the game'); cue('blow','the logo lands',1356)
for i in range(108): P.append(dict(card=1,i=i,n=108))
cue('word','"Play now on Roblox, on any device"',1380); cue('blow','second accent, light runs over the logo',1380); dip(10,0,False); black(6,'black, silence (the film starts again from here)'); at(1458)
C.sort(key=lambda c:c[0])
BAR=.092
# ================================================================= the end card: the key art of the logo, the title slams in, then the call to play
_c={}
def card(i):
    if not _c:
        L=ROOT+'out/logo_final/'; _c['art']=cv2.imread(L+'art1920.jpg'); _c['title']=cv2.imread(L+'title.png',-1); _c['play']=cv2.imread(L+'play.png',-1)
        y,x=np.mgrid[0:H,0:W].astype(np.float32); _c['dark']=np.exp(-(((x-380)/720)**2+((y-220)/330)**2))[...,None]; _c['low']=np.clip((y-800)/200,0,1)[...,None]
        q=np.random.RandomState(12); _c['emb']=q.rand(70,6)
    t=max(i,0); e=1-(1-min(1,t/100))**2; z=1.11-.09*e
    M=np.float32([[z,0,W*.55*(1-z)],[0,z,H*.52*(1-z)]]); o=cv2.warpAffine(_c['art'],M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT_101)
    l=np.zeros((H//4,W//4,3),np.uint8)
    for p in _c['emb']: # sparks rise in front of the art
        py=(p[1]*1.25-(t+60)*(.001+.003*p[2]))%1.25*H; px=p[0]*W+np.sin(t*.04+p[3]*6)*30*p[4]; cv2.circle(l,(int(px*4),int(py*4)),int((.7+2.2*p[5]**3)*16),(50,140,255),-1,cv2.LINE_AA,4)
    l=cv2.add(cv2.GaussianBlur(l,(0,0),.8),cv2.GaussianBlur(l,(0,0),4)); o=cv2.add(o,cv2.resize(l,(W,H))).astype(np.float32)
    def lay_(img,a,s=1.0,cx=0,cy=0,dy=0):
        nonlocal o
        M=np.float32([[s,0,cx*(1-s)],[0,s,cy*(1-s)+dy]]); q=cv2.warpAffine(img,M,(W,H),flags=cv2.INTER_LINEAR); m=q[...,3:].astype(np.float32)*(a/255); o=o*(1-m)+q[...,:3]*m
    n=t-12
    if n>=0:
        k=min(1,(n+1)/4); o*=1-.34*k*_c['dark']; s=1+.30*np.exp(-n/2.4)*np.cos(n*.55)+.02*(1-e); lay_(_c['title'],k,s,480,260)
    n=t-36
    if n>=0: k=min(1,(n+1)/8); o*=1-.5*k*_c['low']; lay_(_c['play'],k,1.0,0,0,40*(1-k)**2)
    o=np.clip(o,0,255).astype(np.uint8)
    if i>=0:
        if 0<=t-12<9: a,b=shake(t-12,16); o=place(o,1.02,a,b)
        if 12<=t<19: o=flash(o,.55*(1-(t-12)/7)**1.5,(210,235,255))
        if t<5: o=cv2.convertScaleAbs(o,alpha=(t+1)/6)
    return o
# ================================================================= drawing one picture
def word_png(id,k): return globals()['_word'](id,k)
import cutlib as _l; _word=_l.word
def duo(g,k): # the game's own picture of ink gets the colour of the beast
    s=cv2.resize(g,(240,135),interpolation=cv2.INTER_AREA); y=cv2.cvtColor(s,cv2.COLOR_BGR2GRAY)
    if ((y<52)|(y>198)).mean()<.70 or (s.max(2).astype(int)-s.min(2)).mean()>34: return g
    d,l,inv=k; v=np.clip((np.arange(256)/255.-.12)/.76,0,1); v=1-v if inv else v; t=np.stack([d[c]+(l[c]-d[c])*v for c in range(3)],1).astype(np.uint8)[None]; return cv2.LUT(cv2.cvtColor(cv2.cvtColor(g,cv2.COLOR_BGR2GRAY),cv2.COLOR_GRAY2BGR),t)
def between(s,f):
    a,b=picture(s,int(f)),picture(s,int(f)+1); e=f-int(f); g=[cv2.cvtColor(cv2.resize(x,(W//4,H//4),interpolation=cv2.INTER_AREA),cv2.COLOR_BGR2GRAY) for x in (a,b)]; d=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM); y,x=np.mgrid[0:H,0:W].astype(np.float32)
    u=cv2.resize(d.calc(g[0],g[1],None),(W,H))*4; v=cv2.resize(d.calc(g[1],g[0],None),(W,H))*4; A=cv2.remap(a,x-u[...,0]*e,y-u[...,1]*e,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE); B=cv2.remap(b,x-v[...,0]*(1-e),y-v[...,1]*(1-e),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE); return cv2.addWeighted(A,1-e,B,e,0)
def base(k):
    "picture k without words and without a transition"
    q=P[k]; i=q['i']
    if q.get('black'): return np.zeros((H,W,3),np.uint8)
    if q.get('card'): return card(i)
    s=q['shot']; g=picture(s,q['f']) if q['f']==int(q['f']) else between(s,q['f'])
    if q.get('ink'): o=impact(place(g,1.0+.03*i),q['ink'][i%len(q['ink'])])
    elif q.get('eye'):
        z=q['eye']; e=i/max(1,q['n']-1); z=z*(1+.10*e) if z>1 else 1+.03*e; dx=(.5-.495)*W*z; dy=(.5-.475)*H*z if z>1 else 0; o=grade(place(g,z,dx,dy),k,gain=1.05,sat=1.1,warm=0,glow=.8)
    elif q.get('dev'):
        kk=q.get('kick',1); z=1.012+(max(0,.05*kk*(1-i/5)) if i<5 else 0); dx,dy=shake(i,9*kk)
        if q.get('push'): z0,z1,cx,cy=q['push']; e=i/max(1,q['n']-1); y=z0+(z1-z0)*e*e; dx+=(.5-cx)*W*(y-1); dy+=(.5-cy)*H*(y-1); z*=y
        o=grade(place(g,z,dx,dy),k,gain=1.08,sat=1.05,warm=.15,glow=.5)
    elif q.get('night'): o=grade(place(g,1+.0012*min(i,70),0,0),k,gain=1.0,warm=.4) # slowly towards the castle
    else:
        kk=q.get('kick',1); z=1.0; dx=dy=0
        if kk: z+=max(0,.03*kk*(1-i/4)) if i<4 else 0; dx,dy=shake(i,8*kk); z+=.01
        if 0<=q.get('since',99)<9 and i>1: a,b=shake(q['since'],9); dx+=a; dy+=b; z+=.012
        if q.get('push'): z0,z1,cx,cy=q['push']; e=i/max(1,q['n']-1); e=e*e*(3-2*e); y=z0+(z1-z0)*e; dx=dx+(.5-cx)*W*(y-1); dy=dy+(.5-cy)*H*(y-1); z=z*y
        z*=1+.035*q.get('drift',1)*i/max(24,q['n']-1) # a slow push in
        if q.get('duo'): g=duo(g,q['duo'])
        o=grade(place(g,z,dx,dy) if (z!=1 or g.shape[1]!=W) else g,k,gain=q.get('gain',1),sat=q.get('sat',1.06),warm=q.get('warm',1),glow=q.get('glow',.38))
    if q.get('calm'):
        m=float(o[::16,::16].mean()); o=cv2.convertScaleAbs(o,alpha=(q['calm']/m)**.8) if m>q['calm'] else o
    if q.get('flash') and i<q['flash']: o=flash(o,.9*(1-i/q['flash'])**1.5)
    return o
def lay(o,k):
    for id,j,n,dy,v in P[k].get('words',[]): o=over(o.copy(),id,int(j*v),min(1,(n-j)/6),dy)
    return o
def draw(k):
    words=True
    for a,b,c,kind,q in T:
        if a<=k<b:
            A=base(min(k,c-1))
            if q.get('words'): A=lay(A,min(k,c-1)); words=False
            o=trans.mix(kind,A,card(-1) if q.get('card') else base(max(k,c)),(k-a+.5)/(b-a),q); break
    else: o=base(k)
    for c,fo,fi in FADE:
        v=(c-k)/(fo+1) if fo and c-fo<=k<c else (k-c+1)/(fi+1) if fi and c<=k<c+fi else None
        if v is not None: o=cv2.convertScaleAbs(o,alpha=v)
    b=BAR if not P[k].get('card') else BAR*max(0,1-P[k]['i']/9)
    o=bars(o.copy(),b)
    if words: o=lay(o,k)
    return cv2.imencode('.jpg',o,[cv2.IMWRITE_JPEG_QUALITY,97])[1]
if __name__=='__main__':
    cv2.setNumThreads(1); what,out=sys.argv[1:3]
    if what=='stills':
        L=[]; c=int(sys.argv[4]) if len(sys.argv)>4 else 6; w=1920//c; h=w*9//16
        for x in sys.argv[3].split(','): L+= r(*[int(y) for y in x.split('-')[:2]],int(x.split('-')[2]) if x.count('-')>1 else 1) if '-' in x else [int(x)]
        s=np.zeros((h*((len(L)+c-1)//c),w*c,3),np.uint8)
        with ProcessPoolExecutor(4) as ex:
            for j,b in enumerate(ex.map(draw,L)): t=cv2.resize(cv2.imdecode(b,1),(w,h),interpolation=cv2.INTER_AREA); cv2.putText(t,str(L[j]),(4,12),0,.42,(0,255,255),1,cv2.LINE_AA); s[j//c*h:j//c*h+h,j%c*w:j%c*w+w]=t
        cv2.imwrite(out,s,[cv2.IMWRITE_JPEG_QUALITY,88]); print(len(L),'of',len(P))
    elif what=='cues':
        json.dump(dict(fps=30,frames=len(P),beat=12,cues=[dict(n=a,t=round(a/30,3),beat=round(a/12,3),kind=b,what=c,**k) for a,b,c,k in C]),open(out.rsplit('.',1)[0]+'.json','w'),indent=0)
        open(out,'w').write(f'{len(P)} pictures, 30 a second, {len(P)/30:.2f} s, 12 pictures = 1 beat (150 a minute)\npicture  second   beat   kind  what\n'+''.join(f'{a:5d}  {a/30:7.3f}  {a/12:6.2f}  {b:5s} {c}{" (until "+str(k["end"])+", "+k.get("way","")+")" if "end" in k else ""}\n' for a,b,c,k in C)); print(len(P),'pictures',round(len(P)/30,2),'s',len(C),'cues; blows off the grid:',[(a,c) for a,b,c,k in C if b=='blow' and a%6]); print('zooms:',[(a,k['end'],k['way']) for a,b,c,k in C if b=='zoom'])
    elif what=='film':
        crf=sys.argv[3] if len(sys.argv)>3 else '19'; a,b=(int(sys.argv[4]),int(sys.argv[5])) if len(sys.argv)>5 else (0,len(P))
        p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','30','-i','-','-c:v','libx264','-preset','veryfast','-crf',crf,'-maxrate','15M','-bufsize','30M','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-vf','scale=out_color_matrix=bt709','-movflags','+faststart',out],stdin=subprocess.PIPE); n=0
        with ProcessPoolExecutor(int(os.environ.get('JOBS',4))) as ex:
            for j in ex.map(draw,range(a,b),chunksize=4): p.stdin.write(cv2.cvtColor(cv2.imdecode(j,1),cv2.COLOR_BGR2RGB).tobytes()); n+=1
        p.stdin.close(); p.wait(); print(n,'pictures',n/30,'s')
