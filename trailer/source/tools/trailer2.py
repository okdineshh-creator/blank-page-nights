"""The final film as one list (cut 2, 1404 pictures). 150 beats a minute at 30 pictures a second: 12 pictures are one beat, every blow falls on a beat or on a half beat.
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
# ---------------------------------------------------------------- 1. the hook: slow motion, the bell falls
cut('hook',r(0,20)+r(22,68,2)+r(69,131),'hook, slow motion: the bell falls towards the player, the Duskwyrm spreads its wings',bars=1,kick=0); word('forge_a_beast','"Forge a Beast" is written, stays, fades',8,82); at(108)
cut('hook',[130,131,132,133],'four pictures of ink: white, black, red, black. The slow motion tears',ink=[1,0,2,0])
move('tear',2,8,'the picture is torn in two like paper'); at(112)
# ---------------------------------------------------------------- 2. choose your grimoire
w=now(); cue('cut','choose your grimoire')
for j,(c,n) in enumerate(zip([0,1,2,3,5],[7,6,5,5,4])): cut(f'c_{c:02d}',[min(x,5) for x in r(0,n-1)] if c==0 else r(0,n-1),f'grimoire {j+1} of 6 (faster and faster)',kick=.6)
cut('c_14',r(0,17)+[17,17],'the last grimoire stands still and opens: this one is yours',kick=1.3); word('choose','"Choose your grimoire"',w,now()-w)
move('dive',6,6,'the camera falls into the book','in',at=(.5,.52)); at(159)
S=lambda e,t: cut('s_'+e,r(1,18),f'spell: {t}, the hand goes up',hits={10:f'spell: {t} strikes'})
S('fire2','fire'); move('melt',4,5,'heat haze, a rising edge of fire eats the picture'); S('air','a whirlwind'); move('twist',5,5,'the whirlwind twists the picture and lets it go'); S('storm','lightning'); move('bolt',3,5,'lightning splits the picture in two'); S('paper','paper cranes')
# ---------------------------------------------------------------- 3. forge your beast
move('burn',7,8,'the picture is paper and burns away with a glowing edge'); at(231)
w=now(); cut('forge',r(40,52),'forge: the emblem falls into the bowl',hits={43:'it sizzles'},sat=1.05); cut('forge',r(130,142),'forge: the next emblem',hits={130:'it sizzles',138:'the last one'},sat=1.05); cut('forge',r(236,249),'forge: the bellows',hits={241:'the bellows push'},sat=1.05)
word('forge','"Forge your beast"',w+6,56)
cut('forge',r(288,299),'forge: the hammer comes down',hits={293:'hammer blow'},sat=1.05); cut('forge',r(385,399)+[399],'forge: the last blow',hits={390:'the great hammer blow'},sat=1.05,calm=112); at(299)
F_=sorted(int(os.path.basename(x)[:4]) for x in glob.glob(F+'/forge/*.jpg')); L=[x for x in F_ if 424<=x<=501][:48]; cut('forge',[x for i,x in enumerate(L) if i%4!=3],'forge: it groans, the letters climb from F upwards',hits={441:'a groan and steam',475:'steam'},sat=1.05,calm=66)
cut('forge',r(534,563)[::5]+r(541,563)[-18:],'forge: the seams crack, light shoots out',hits={552:'a crack'},sat=1.05,calm=92); at(359)
cut('forge',[564,565,566,567,568,568,569,569,570,571,571,572,573,573,574,574,575,576,576,577,578,578,579,580,581],'forge: TOTAL SILENCE, everything stands still',sat=1.05); at(384)
# ---------------------------------------------------------------- 4. no knight: a devil breaks out of the forge
K=dict(sat=1.06,warm=.1,glow=.34); cut('forge',r(582,584),'THE BURST: white light, then all colour is gone',hits={582:'THE BURST, the greatest blow of the first half'},sat=1.05)
cut('dead',r(11,19),'devil (Deadweight): a crack of white light stands in the dark hall',hits={11:'the crack tears open'},**K); cut('dead',r(24,35),'devil: claws reach through the crack and tear it apart',hits={24:'claws',30:'they pull'},push=(1.0,1.18,.5,.45),**K)
cut('dead',[36,37,38,44,45,46,47,48,49,50,51,52],'devil: two red eyes open in the dark',hits={44:'the red eyes open'},push=(1.18,1.62,.5,.30),**K); cue('zoom','slowly towards the red eyes',408,end=419,way='in')
cut('dead',[82]+r(82,92),'devil: it breaks out',hits={82:'it breaks out, stones fly'},push=(1.35,1.0,.5,.5),kick=1.6,**K); cue('zoom','thrown back from it',420,end=430,way='out')
cut('dead',r(98,103)+[round(104+j*.667,2) for j in range(21)]+[119,121,123],'devil: it stands in the hall, black wings, a red sun on its chest, it ROARS',hits={98:'it lands, the wings open',104:'THE ROAR'},push=(1.0,1.34,.5,.56),kick=1.8,**K); at(462)
# ---------------------------------------------------------------- 5. unleash it: four ultimates, each with ink of its own colour
move('ring',1,10,'the roar runs outwards as a shock wave and carries the next picture',at=(.5,.5))
w=now(); cut('u_drownlight',[55]*3+r(56,66),'ultimate: Drownlight (deep water)',push=(1.45,1.2,.50,.74),hits={55:'ink: the water falls'},duo=((70,22,0),(255,246,206),0)); move('wave',4,6,'the water runs down the lens')
cut('u_archdrake',r(37,48),'ultimate: Archfiend Drake (a sun of fire), it rises',push=(1.0,1.12,.5,.4)); cut('u_archdrake',r(57,60)+[61,61,62,62,63]+r(63,75)+[76,76,77,78],'Archfiend Drake: the sun falls',push=(1.2,1.0,.5,.7),hits={61:'ink: the sun hits the ground',76:'ink: it stands in the fire'},duo=((8,0,34),(70,196,255),0))
move('freeze',7,6,'frost grows over the fire'); at(514); cut('u_hollowstag',r(27,39),'ultimate: Hollow Stag (winter), it comes',push=(1.0,1.12,.5,.4)); cut('u_hollowstag',r(58,70)+[71]*3+r(72,80),'Hollow Stag: a crown of ice grows',push=(1.5,1.22,.46,.66),hits={71:'ink: the ice breaks'},duo=((84,34,12),(255,250,236),1))
move('shatter',1,11,'the ice bursts into shards that fly at us',at=(.5,.5)); at(552); cut('u_colossus',r(42,52),'ultimate: Colossus (rock and lava), it stands up',push=(1.0,1.1,.5,.55)); cut('u_colossus',[60]+[61]*4+r(62,75)+[76,76]+r(77,82),'Colossus: both fists',push=(1.15,1.0,.42,.72),hits={61:'ink: both fists',76:'ink: once more'},duo=((0,0,0),(40,66,236),0))
word('unleash','"Unleash it"',w+4,74)
# ---------------------------------------------------------------- 6. lands, run, bosses
move('whipv',4,6,'the blow throws the camera into the sky, it lands in the next world',way_=1); at(590); w=now()
for j,(id,t) in enumerate((('paperwood','the paper forest'),('kiteReach','the land of kites'),('mirrorwinter','the mirror winter, snow'))):
    if j==1: move('rush',3,4,'straight through the burst barrier into the next land')
    if j==2: move('mirror',4,7,'the picture is a wall of mirrors, every mirror turns round and shows the mirror winter')
    cut('f_'+id,r(0,17),f'land: {t}, low flight over the road',hits={10:'the wave of enemies is struck',16:'the barrier bursts, straight through it'},kick=0)
move('rush',3,4,'straight through the barrier into the run'); cut('run',[17,18,19,20,22,22,23,24,25,26,26,27,28,29,30,31,32,33],'speed run: wave, barrier, wave',hits={22:'a wave is struck',32:'the barrier bursts'},kick=0); word('lands','"Six lands"',w,62)
move('whip',4,5,'whip pan'); at(662)
w=now(); cut('b_kilnjaw',r(7,24),'boss: Kilnjaw swings its hammer at us',hits={23:'the hammer fills the picture'},gain=1.05); move('rush',2,5,'through the hammer','in',at=(.5,.45)); cut('b_frost',r(6,26),'boss: the frost queen under northern lights',hits={22:'ice rings'}); move('slice',4,7,'blades cut the picture into stripes'); cut('b_duke',r(14,29)+[29,29],'boss: the duke jumps from the gate',hits={27:'he lands'})
word('bosses','"Twelve bosses"',w,now()-w)
# ---------------------------------------------------------------- 7. train, be reborn, together, and back to the bell
move('page',5,8,'a page of the book is turned'); at(719)
w=now(); cut('train',r(2,35),'Power Level Grinding: spells against the bell, golden shards fly into the player',hits={2:'the bell is struck',21:'the bell is struck, harder'}); word('train','"Train harder"',w,now()-w)
move('flare',6,7,'golden light swallows the picture'); at(753); w=now(); cut('rebirth',r(0,50),'rebirth under the bell on the hill, slow motion, light rises around the player',hits={27:'REBIRTH: the light bursts'},kick=.5); word('reborn','"Be reborn"',w+9,42)
move('cape',6,8,'a cape sweeps past the lens'); at(804); w=now(); cut('clan',r(4,47),'four clans side by side with their beasts, slow heavy steps',hits={16:'a heavy step',40:'a heavy step'},kick=.4); cue('blow','cut to the front: a step',828); word('friends','"Bring your friends"',w+4,40)
move('spin',5,6,'the camera rolls over'); at(848); cut('payoff',r(0,4)+[4]+r(5,46),'back to the hook: the bell lands beside the player',hits={4:'the bell crashes down',33:'the Duskwyrm bites, purple lightning',45:'the last bite'})
cut('payoff',[45,46,44,46],'four pictures of ink, then nothing',ink=[1,0,2,0]); at(900)
# ---------------------------------------------------------------- 8. the devil heard you
black(12,'black, dead silence'); w=now(); black(54,'black, words only'); word('devil','"The devil heard you" (whisper, breath)',w,54,speed=1.4); black(6,'black'); at(972)
for id,n,z in (('deadweight',18,1.62),('halfpast',12,1.7),('strikethrough',12,1.7),('quillflock',9,1.8),('bottomwell',9,1.85),('rimejaw',6,1.9),('wick',3,1.5),('blockquote',3,2.0),('proofglare',3,2.1),('lastword',3,2.2)): cut('eye_'+id,r(61,61+n-1),f'eye of {id.replace("wick","snuffwick") if id=="wick" else id} opens (faster and faster)',eye=z)
at(1050); cut('ten',r(0,21),'all ten eyes at once, everybody looks at you',eye=1.0,kick=1.0); black(8,'black, breath held'); at(1080)
cut('dw_face',r(0,23),'Deadweight: the face close, it grins, red light grows',dev=1,kick=1.4); cut('dw_wings',r(0,31)+[31],'Deadweight: the wings burst open in front of the castle',hits={0:'wings burst open'},dev=1,kick=1.6,push=(1.0,1.26,.5,.52))
cut('dw_wings',[31,30,31],'three pictures of ink',ink=[2,1,0]); at(1140)
cut('dw_clash',[0,0]+r(0,29),'kid against adult: fist against fist',hits={0:'the fists meet',16:'the shock runs through the castle'},dev=1,kick=1.8,push=(1.0,1.2,.5,.56)); w=now()
cut('dw_fists',r(0,44),'the fists press against each other, everything turns red',dev=1,kick=.8); word('coming','"They are coming"',w,45,dy=325)
cut('dw_fists',[44,43],'two pictures of ink, red and black',ink=[2,0]); black(5,'black, SILENCE before the largest blow'); at(1224)
# ---------------------------------------------------------------- 9. title, through the eye, the logo
w=now(); cut('night',r(0,55)+r(58,77)+r(70,77),'title: the castle at night, "Blank Page Nights" slams in, then "Forge a Beast" in gold',hits={0:'the largest blow, the title slams in',14:'"Forge a Beast" in gold',62:'the moon blinks: it is an eye'},night=1,flash=6,kick=0); word('title','title',w,200)
move('eye',14,0,'the camera flies through the eye of the moon, the logo already stands in it','in',at=(1590,176),r=65,words=1,card=1); at(1308)
cue('cut','end card: the logo of the game'); cue('blow','the logo lands')
for i in range(84): P.append(dict(card=1,i=i,n=84))
word('play','"Play now on Roblox"',1332,90,dy=-42); word('device','"On any device"',1344,90,dy=-30); cue('blow','second accent, light runs over the logo',1356); black(12,'black, silence (the film starts again from here)'); at(1404)
C.sort(key=lambda c:c[0])
# ================================================================= the end card
_c={}
def rr(i,x0,y0,x1,y1,q,t,c=255):
    for a,b in (((x0+q,y0),(x1-q,y0)),((x0+q,y1),(x1-q,y1)),((x0,y0+q),(x0,y1-q)),((x1,y0+q),(x1,y1-q))): cv2.line(i,a,b,c,t,cv2.LINE_AA)
    for x,y,s in ((x0+q,y0+q,180),(x1-q,y0+q,270),(x1-q,y1-q,0),(x0+q,y1-q,90)): cv2.ellipse(i,(x,y),(q,q),0,s,s+90,c,t,cv2.LINE_AA)
def paste(o,rgb,a,cx,cy,s): # rgb uint8, a 0..1 float, centre and size
    h,w=a.shape; M=np.float32([[s,0,cx-w*s/2],[0,s,cy-h*s/2]]); x0,y0=max(0,int(cx-w*s/2)-2),max(0,int(cy-h*s/2)-2); x1,y1=min(W,int(cx+w*s/2)+3),min(H,int(cy+h*s/2)+3)
    if x1<=x0 or y1<=y0: return
    M[0,2]-=x0; M[1,2]-=y0; c=cv2.warpAffine(rgb,M,(x1-x0,y1-y0),flags=cv2.INTER_AREA if s<.6 else cv2.INTER_LINEAR).astype(np.float32); m=cv2.warpAffine(a,M,(x1-x0,y1-y0),flags=cv2.INTER_LINEAR)[...,None]; o[y0:y1,x0:x1]=o[y0:y1,x0:x1]*(1-m)+c*m
def card(i):
    g=trans.grid()
    if not _c:
        ic=cv2.imread(ICON); b=cv2.resize(ic,(520,520),interpolation=cv2.INTER_AREA)[114:114+293]; _c['bg']=cv2.resize(cv2.GaussianBlur(b,(0,0),20),(2080,1172),interpolation=cv2.INTER_CUBIC)
        m=np.zeros((1024,1024),np.uint8); q=170; cv2.rectangle(m,(q,0),(1023-q,1023),255,-1); cv2.rectangle(m,(0,q),(1023,1023-q),255,-1); [cv2.circle(m,p,q,255,-1) for p in ((q,q),(1023-q,q),(q,1023-q),(1023-q,1023-q))]; e=np.zeros((1024,1024),np.uint8); rr(e,9,9,1014,1014,q-9,14); e=e[...,None]/255.
        _c['icon']=((ic*(1-e*.9)+np.array([170,222,255])*e*.9).astype(np.uint8),cv2.GaussianBlur(m,(0,0),1.2).astype(np.float32)/255)
        p,y=word_png('title',80); a=p[...,3]; ys,xs=np.where(a>24); p=cv2.copyMakeBorder(p[ys.min():ys.max()+1,xs.min():xs.max()+1],50,50,50,50,cv2.BORDER_CONSTANT,value=(0,0,0,0)); _c['mark']=(p[...,:3].copy(),p[...,3].astype(np.float32)/255); D=[]
        for k in range(4): # small drawings: computer, tablet, phone, controller
            d=np.zeros((400,520),np.uint8)
            if k==0: rr(d,60,60,460,300,26,16); cv2.line(d,(200,350),(320,350),255,16,cv2.LINE_AA); cv2.line(d,(260,300),(260,350),255,16,cv2.LINE_AA)
            if k==1: rr(d,90,70,430,330,34,16); cv2.circle(d,(396,200),9,255,-1,cv2.LINE_AA)
            if k==2: rr(d,175,40,345,360,34,16); cv2.line(d,(235,322),(285,322),255,12,cv2.LINE_AA)
            if k==3: rr(d,50,90,470,310,108,16); cv2.line(d,(120,200),(200,200),255,16,cv2.LINE_AA); cv2.line(d,(160,160),(160,240),255,16,cv2.LINE_AA); cv2.circle(d,(385,170),17,255,-1,cv2.LINE_AA); cv2.circle(d,(335,226),17,255,-1,cv2.LINE_AA)
            D.append((np.full((400,520,3),255,np.uint8),d.astype(np.float32)/255))
        _c['dev']=D; q=np.random.RandomState(12); _c['emb']=q.rand(90,6)
    t=max(i,0); beat=np.exp(-(t%12)/3.5) if i>=0 else 0; land=np.exp(-t/3.2)*np.cos(t*.85) if i>=0 else 0; z=1+.0008*t+.05*max(0,land)*(i>=0); M=np.float32([[z,0,W/2-1040*z],[0,z,H/2-586*z]]); o=cv2.warpAffine(_c['bg'],M,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101).astype(np.float32)*.50
    ix,iy=W/2,250; x=cv2.resize(g['x'],(W//4,H//4)); y=cv2.resize(g['y'],(W//4,H//4))+H/2-iy; d=np.sqrt(x*x+y*y); a=np.arctan2(y,x); ray=np.clip(np.sin(a*7+t*.022)*np.sin(a*11-t*.031)+.15,0,1)**1.6*np.exp(-d/620)*(.55+.5*beat+1.4*max(0,land)); glow=np.exp(-(d/330)**2)*(.55+.35*beat+1.0*max(0,land))
    l=(ray[...,None]*np.array([70,150,255])+glow[...,None]*np.array([60,130,255])).astype(np.float32)
    for e in _c['emb']: # sparks rise from the fire
        py=(e[1]*1.25-(t+60)*(.0016+.0042*e[2]))%1.25*H; px=(e[0]*W+np.sin(t*.05+e[3]*6)*40*e[4]); s=1+2.6*e[5]**3; cv2.circle(l,(int(px/4*16),int(py/4*16)),int(s*.62*16),(60,150,255),-1,cv2.LINE_AA,4)
    l=cv2.GaussianBlur(l,(0,0),1.0)+cv2.GaussianBlur(l,(0,0),5)*.8
    if 0<=t<12 and i>=0: q=140+t*150; l+=(np.exp(-((d-q)/(16+4*t))**2)*(1-t/12)*1.0)[...,None]*np.array([150,215,255],np.float32)
    o+=cv2.resize(l,(W,H),interpolation=cv2.INTER_LINEAR); o*=(1-.62*np.clip(g['d']/1101,0,1)**2.2)[...,None]; b=1+.13*land*(i>=0)+.022*beat
    sh=np.zeros((H//8,W//8),np.float32); cv2.rectangle(sh,(int((ix-205*b)/8),int((iy-190*b)/8)),(int((ix+205*b)/8),int((iy+222*b)/8)),1,-1); o*=(1-.6*cv2.resize(cv2.GaussianBlur(sh,(0,0),4),(W,H)))[...,None]
    rgb,al=_c['icon']; paste(o,rgb,al,ix,iy,400/1024*b); mk,ma=_c['mark']; b2=1+.10*(np.exp(-max(0,t-2)/3.2)*np.cos(max(0,t-2)*.85) if i>=0 else 0)+.010*beat
    if 46<=t<66: h,w=ma.shape; xx=np.arange(w)[None]-np.arange(h)[:,None]*-.5; q=-300+(t-46)/20*(w+700); k=np.exp(-((xx-q)/85)**2)[...,None]; mk=np.clip(mk+k*150,0,255).astype(np.uint8)
    paste(o,np.zeros_like(mk),cv2.GaussianBlur(ma,(0,0),9)*.75,W/2,592,1080/(ma.shape[1]-100)*b2); paste(o,mk,ma,W/2,586,1080/(ma.shape[1]-100)*b2)
    for k,(cx,n) in enumerate(((500,36),(625,39),(1285,42),(1410,45))):
        if t>=n: e=t-n; s=.21*(1+.7*np.exp(-e/2.2)*np.cos(e*.9)); rgb,al=_c['dev'][k]; paste(o,rgb,al*min(1,(e+1)/3),cx,938,s)
    o=np.clip(o,0,255).astype(np.uint8)
    if i>=0:
        kx=ky=0
        for n,p in ((0,26),(24,10)):
            if 0<=t-n<9: a,b=shake(t-n,p); kx+=a; ky+=b
        if kx or ky: o=place(o,1.03,kx,ky)
        if t<6: o=flash(o,.85*(1-t/6)**1.5)
        if t>=80: o=cv2.convertScaleAbs(o,alpha=max(0,(84-t)/5))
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
        if kk: z+=max(0,.05*kk*(1-i/4)) if i<4 else 0; dx,dy=shake(i,9*kk); z+=.012
        if 0<=q.get('since',99)<9 and i>1: a,b=shake(q['since'],15); dx+=a; dy+=b; z+=.02
        if q.get('push'): z0,z1,cx,cy=q['push']; e=i/max(1,q['n']-1); e=e*e*(3-2*e); y=z0+(z1-z0)*e; dx=dx+(.5-cx)*W*(y-1); dy=dy+(.5-cy)*H*(y-1); z=z*y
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
    if P[k].get('bars'): o=bars(o.copy(),.075)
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
