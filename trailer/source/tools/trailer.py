"""The whole film as one list. 150 beats a minute at 30 pictures a second: 12 pictures are one beat, every blow falls on a beat or on a half beat.
python3 trailer.py stills out.jpg 0,30,70 [columns]   a sheet of single pictures
python3 trailer.py cues  out.txt                      picture number, shot, what happens (for the sound), and the same as .json beside it
python3 trailer.py film  out.mp4 [crf] [from to]      the film, silent"""
import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from cutlib import *
from concurrent.futures import ProcessPoolExecutor
P=[]; C=[] # P: every picture of the film as a small order that can be drawn on its own; C: what happens when
def r(a,b,s=1): return list(range(a,b+1,s))
def now(): return len(P)
def cue(kind,what,at=None): C.append(((now() if at is None else at),kind,what))
def cut(shot,seq,name=None,hits=None,**k):
    """seq = the pictures of the shot in the order they are shown (twice the same = the blow stands still for a moment); hits = {picture: what happens}"""
    a=now(); cue('cut',name or shot); seen=set(); last=-99
    for i,n in enumerate(seq):
        q=dict(k,shot=shot,f=n,i=i,n=len(seq))
        if hits and n in hits:
            if n not in seen: cue('blow',hits[n]); seen.add(n); last=i
        q['since']=i-last; P.append(q)
    return a
def black(n,name='black'): 
    cue('cut',name)
    for i in range(n): P.append(dict(black=1,i=i,n=n))
def word(id,text,start,length,dy=0): 
    cue('word',text,start)
    for j in range(length):
        if start+j<len(P): P[start+j].setdefault('words',[]).append((id,j,length,dy))
def upto(k): # the words may run over several cuts: how many pictures until picture k
    return k-now()
# ---------------------------------------------------------------- 1. the hook: slow motion, the bell falls
s=cut('hook',r(0,131),'hook, slow motion: the bell falls towards the player, the Duskwyrm spreads its wings',bars=1,kick=0); word('forge_a_beast','"Forge a Beast" is written, stays, fades',14,82)
cut('hook',[130,131,132,133],'four pictures of ink: white, black, red, black. The slow motion tears',ink=[1,0,2,0])
# ---------------------------------------------------------------- 2. choose your grimoire
w=now(); L=[7,6,5,5,4,4,4,3,3,3,3,3,3,3]
for j,(c,n) in enumerate(zip([0,1,2,3,4,5,6,7,9,11,8,10,12,13],L)): cut(f'c_{c:02d}',r(0,n-1),f'grimoire {j+1} of 15 (they go by faster and faster)',kick=.6) # the fast ones are sorted by day and night, or the light would flicker
cut('c_14',r(0,14),'the last grimoire stands still and opens: this one is yours',kick=1.3); word('choose','"Choose your grimoire"',w,now()-w)
for e,t in (('fire2','fire'),('air','a whirlwind'),('frost','ice'),('storm','lightning'),('sound','a bell of sound'),('paper','paper cranes')): cut('s_'+e,r(1,18),f'spell: {t}, the hand goes up',hits={10:f'spell: {t} strikes'})
# ---------------------------------------------------------------- 3. forge your beast
w=now(); cut('forge',r(40,52),'forge: the emblem falls into the bowl',hits={43:'it sizzles'},sat=1.05); cut('forge',r(130,142),'forge: the next emblem',hits={130:'it sizzles',138:'the last one'},sat=1.05); cut('forge',r(236,249),'forge: the bellows',hits={241:'the bellows push'},sat=1.05)
word('forge','"Forge your beast"',w,now()-w)
cut('forge',r(288,299),'forge: the hammer comes down',hits={293:'hammer blow 1'},sat=1.05); cut('forge',r(333,344),'forge: the hammer again',hits={338:'hammer blow 2'},sat=1.05); cut('forge',r(385,399)+[399],'forge: the last blow',hits={390:'hammer blow 3, the great one'},sat=1.05)
F_=sorted(int(os.path.basename(x)[:4]) for x in glob.glob(F+'/forge/*.jpg')); cut('forge',[x for x in F_ if 424<=x<=501][:48],'forge: it groans, the letters climb from F upwards',hits={441:'a groan and steam',459:'a groan',475:'steam',493:'a groan'},sat=1.05)
cut('forge',r(534,563)[::5]+r(541,563)[-18:],'forge: the seams crack, light shoots out',hits={552:'a crack'},sat=1.05)
cut('forge',[564,565,566,567,568,568,569,569,570,571,571,572,573,573,574,574,575,576,576,577,578,578,579,580,581],'forge: TOTAL SILENCE, everything stands still',sat=1.05)
cut('forge',r(582,635),'forge: it bursts, the Gatewarden stands in it',hits={582:'THE BURST, the greatest blow of the first half',620:'the Gatewarden roars'},sat=1.05)
# ---------------------------------------------------------------- 4. unleash it: nine ultimates, every one with a picture of ink on the beat
w=now(); cut('u_gatewarden',r(55,60)+[61]*3+r(62,68),'ultimate: Gatewarden (rank S, stone and iron)', push=(1.0,1.2,.52,.78),hits={61:'ink: its fists'}); cut('u_shardtail',r(41,48)+[49]*3+r(50,58),'ultimate: Shardtail (glass)', push=(1.0,1.34,.46,.72),hits={49:'ink: glass'}); 
word('unleash','"Unleash it"',w,now()-w)
cut('u_drownlight',[55]*3+r(56,66),'ultimate: Drownlight (deep water)', push=(1.45,1.2,.50,.74),hits={55:'ink: the water falls'}); cut('u_veilstalker',r(45,48)+[49,49,50]+r(51,58),'ultimate: Veilstalker (shadow, claws)', push=(1.12,1.4,.5,.70),hits={49:'ink: claws'})
cut('u_hellmaw',r(42,48)+[49,49,50]+r(51,53),'ultimate: Hellmaw (fire)', push=(1.0,1.15,.5,.5),hits={49:'ink: the bite'}); cut('u_hellmaw',r(69,76),'Hellmaw: the ground erupts', push=(1.18,1.0,.5,.6),hits={69:'eruption'},kick=1.6)
cut('u_hollowstag',r(27,41),'ultimate: Hollow Stag (winter), it comes',push=(1.0,1.12,.5,.4)); cut('u_hollowstag',r(58,70)+[71]*3+r(72,80),'Hollow Stag: a crown of ice grows', push=(1.5,1.22,.46,.66),hits={71:'ink: the ice breaks'})
cut('u_archdrake',r(37,50),'ultimate: Archfiend Drake (a sun of fire), it rises',push=(1.0,1.12,.5,.4)); cut('u_archdrake',r(57,60)+[61,61,62,62,63]+r(63,75)+[76,76,77,78],'Archfiend Drake: the sun falls', push=(1.2,1.0,.5,.7),hits={61:'ink: the sun hits the ground',76:'ink: it stands in the fire'})
cut('u_colossus',r(42,54),'ultimate: Colossus (rock and lava), it stands up',push=(1.0,1.1,.5,.55)); cut('u_colossus',[60]+[61]*4+r(62,75)+[76,76]+r(77,82),'Colossus: both fists', push=(1.15,1.0,.42,.72),hits={61:'ink: both fists',76:'ink: once more'})
cut('u_duskwyrm',r(28,50),'ultimate: Duskwyrm (night), the moon goes dark', push=(1.16,1.0,.5,.56),gain=1.25); cut('u_duskwyrm',r(62,66)+[67]*4+r(68,81)+[82]*3+[83,83,84,84,84],'Duskwyrm: the night falls', push=(1.0,1.14,.36,.72),hits={67:'ink: the night falls',82:'ink: it closes'},gain=1.25,white=3)
# ---------------------------------------------------------------- 5. six lands, twelve bosses
w=now()
for id,t in (('chimewick','the bell town at evening'),('paperwood','the paper forest'),('kilnDeep','the red kiln valley'),('saltstair','the white sea stairs'),('kiteReach','the land of kites'),('mirrorwinter','the mirror winter, snow')): cut('f_'+id,r(0,17),f'land: {t}, low flight over the road',hits={10:'the wave of enemies is struck',16:'the barrier bursts, straight through it'},kick=0)
word('lands','"Six lands"',w,60)
w=now(); cut('b_kilnjaw',r(7,24),'boss: Kilnjaw swings its hammer at us',hits={23:'the hammer fills the picture'},gain=1.05); cut('b_tide',r(6,26),'boss: the king of the tide',hits={22:'it strikes, water on both sides'},gain=1.2); cut('b_duke',r(14,29),'boss: the duke jumps from the gate',hits={27:'he lands'}); cut('b_frost',r(7,26),'boss: the frost queen under northern lights',hits={22:'ice rings',26:'a second ring'},gain=1.15); cut('b_crease',r(9,28),'boss: the folded one',hits={22:'it unfolds and strikes'})
word('bosses','"Twelve bosses"',w,60)
# ---------------------------------------------------------------- 6. break every barrier, train harder, walk, and back to the bell
w=now(); cut('run',[0,0]+r(0,12)+[13,14,15,16,17,18,19,20]+[22,23,24,25,26,27,28,29,30]+[32,33,34,35,36,37,38,40,42]+r(43,47),'speed run: wave, barrier, wave, barrier without stopping',hits={3:'a wave is struck',12:'barrier bursts',22:'a wave is struck',32:'barrier bursts',43:'the last wave and barrier'},kick=0)
word('walls','"Break every barrier"',w,now()-w)
w=now(); cut('train',r(2,35),'Power Level Grinding: spells against the bell, golden shards fly into the player',hits={2:'the bell is struck',21:'the bell is struck, harder'}); 
cut('aura',r(30,58),'aura walk in slow motion, hands in the pockets, footprints glow',kick=.4); word('train','"Train harder"',w,now()-w)
cut('payoff',r(0,4)+[4]+r(5,46),'back to the hook: the bell lands beside the player',hits={4:'the bell crashes down',33:'the Duskwyrm bites, purple lightning',45:'the last bite'})
cut('payoff',[45,46,44,46],'four pictures of ink, then nothing',ink=[1,0,2,0])
# ---------------------------------------------------------------- 7. the devil heard you
black(18,'black, dead silence'); w=now(); black(66,'black, words only'); word('devil','"The devil heard you" (whisper, breath)',w,66); black(6,'black')
for id,n,z in (('deadweight',18,1.62),('halfpast',12,1.7),('strikethrough',12,1.7),('quillflock',9,1.8),('bottomwell',9,1.85),('rimejaw',6,1.9),('wick',6,1.5),('blockquote',6,2.0),('proofglare',6,2.1),('lastword',6,2.2)): cut('eye_'+id,r(61,61+n-1),f'eye of {id.replace("wick","snuffwick") if id=="wick" else id} opens (faster and faster)',eye=z)
cut('ten',r(0,21),'all ten eyes at once, everybody looks at you',eye=1.0,kick=1.0); black(8,'black, breath held')
cut('dw_face',r(0,23),'Deadweight: the face close, it grins, red light grows',dev=1,kick=1.4); cut('dw_wings',r(0,31)+[31],'Deadweight: the wings burst open in front of the castle',hits={0:'wings burst open'},dev=1,kick=1.6,push=(1.0,1.26,.5,.52))
cut('dw_wings',[31,30,31],'three pictures of ink',ink=[2,1,0])
cut('dw_clash',[0,0]+r(0,29),'kid against adult: fist against fist',hits={0:'the fists meet',16:'the shock runs through the castle'},dev=1,kick=1.8,push=(1.0,1.2,.5,.56)); w=now()
cut('dw_fists',r(0,44),'the fists press against each other, everything turns red',dev=1,kick=.8); word('coming','"They are coming"',w,45,dy=325)
cut('dw_fists',[44,43],'two pictures of ink, red and black',ink=[2,0]); black(5,'black, SILENCE before the largest blow')
# ---------------------------------------------------------------- 8. the title
w=now(); cut('night',r(0,55)+r(58,77),'title: the castle at night, "Blank Page Nights" slams in, then "Forge a Beast" in gold',hits={0:'the largest blow, the title slams in',14:'"Forge a Beast" in gold',62:'the moon blinks: it is an eye'},night=1,flash=6,kick=0); word('title','title',w,76)
black(8,'black, silence (the film starts again from here)')
C.sort(key=lambda c:c[0])
# ================================================================= drawing one picture
def draw(k):
    q=P[k]; i=q['i']
    if q.get('black'): o=np.zeros((H,W,3),np.uint8)
    else:
        s=q['shot']; g=picture(s,q['f'])
        if q.get('ink'): o=impact(place(g,1.0+.03*i),q['ink'][i%len(q['ink'])])
        elif q.get('eye'):
            z=q['eye']; e=i/max(1,q['n']-1); z=z*(1+.10*e) if z>1 else 1+.03*e; dx=(.5-.495)*W*z; dy=(.5-.475)*H*z if z>1 else 0; o=grade(place(g,z,dx,dy),k,gain=1.05,sat=1.1,warm=0,glow=.8)
        elif q.get('dev'):
            kk=q.get('kick',1); z=1.012+(max(0,.05*kk*(1-i/5)) if i<5 else 0); dx,dy=shake(i,9*kk)
            if q.get('push'): z0,z1,cx,cy=q['push']; e=i/max(1,q['n']-1); y=z0+(z1-z0)*e*e; dx+=(.5-cx)*W*(y-1); dy+=(.5-cy)*H*(y-1); z*=y
            o=grade(place(g,z,dx,dy),k,gain=1.08,sat=1.05,warm=.15,glow=.5)
        elif q.get('night'): o=grade(g,k,gain=1.0,warm=.4)
        else:
            kk=q.get('kick',1); z=1.0; dx=dy=0
            if kk: z+=max(0,.05*kk*(1-i/4)) if i<4 else 0; dx,dy=shake(i,9*kk); z+=.012
            if 0<=q.get('since',99)<9 and i>1: a,b=shake(q['since'],15); dx+=a; dy+=b; z+=.02
            if q.get('push'): z0,z1,cx,cy=q['push']; e=i/max(1,q['n']-1); e=e*e*(3-2*e); y=z0+(z1-z0)*e; dx=dx+(.5-cx)*W*(y-1); dy=dy+(.5-cy)*H*(y-1); z=z*y
            o=grade(place(g,z,dx,dy) if (z!=1 or g.shape[1]!=W) else g,k,gain=q.get('gain',1),sat=q.get('sat',1.06))
        if q.get('white') and q['n']-i<=q['white']: o=flash(o,.28*(q['white']-(q['n']-i)+1))
        if q.get('flash') and i<q['flash']: o=flash(o,.9*(1-i/q['flash'])**1.5)
    if q.get('bars'): o=bars(o.copy(),.075)
    for id,j,n,dy in q.get('words',[]): o=over(o.copy(),id,j,min(1,(n-j)/6),dy)
    return cv2.imencode('.jpg',o,[cv2.IMWRITE_JPEG_QUALITY,97])[1]
if __name__=='__main__':
    what,out=sys.argv[1:3]
    if what=='stills':
        L=[]; c=int(sys.argv[4]) if len(sys.argv)>4 else 6; w=1920//c; h=w*9//16
        for x in sys.argv[3].split(','): L+= r(*[int(y) for y in x.split('-')[:2]],int(x.split('-')[2]) if x.count('-')>1 else 1) if '-' in x else [int(x)]
        s=np.zeros((h*((len(L)+c-1)//c),w*c,3),np.uint8)
        with ProcessPoolExecutor(3) as ex:
            for j,b in enumerate(ex.map(draw,L)): t=cv2.resize(cv2.imdecode(b,1),(w,h),interpolation=cv2.INTER_AREA); cv2.putText(t,str(L[j]),(6,16),0,.5,(0,255,255),1,cv2.LINE_AA); s[j//c*h:j//c*h+h,j%c*w:j%c*w+w]=t
        cv2.imwrite(out,s); print(len(L),'of',len(P))
    elif what=='cues':
        json.dump(dict(fps=30,frames=len(P),beat=12,cues=[dict(n=a,t=round(a/30,3),beat=round(a/12,3),kind=b,what=c) for a,b,c in C]),open(out.rsplit('.',1)[0]+'.json','w'),indent=0)
        open(out,'w').write(f'{len(P)} pictures, 30 a second, {len(P)/30:.2f} s, 12 pictures = 1 beat (150 a minute)\npicture  second   beat   kind  what\n'+''.join(f'{a:5d}  {a/30:7.3f}  {a/12:6.2f}  {b:5s} {c}\n' for a,b,c in C)); print(len(P),'pictures',round(len(P)/30,2),'s',len(C),'cues; blows off the grid:',[(a,c) for a,b,c in C if b=='blow' and a%6])
    elif what=='film':
        crf=sys.argv[3] if len(sys.argv)>3 else '19'; a,b=(int(sys.argv[4]),int(sys.argv[5])) if len(sys.argv)>5 else (0,len(P))
        p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','30','-i','-','-c:v','libx264','-preset','veryfast','-crf',crf,'-maxrate','15M','-bufsize','30M','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-vf','scale=out_color_matrix=bt709','-movflags','+faststart',out],stdin=subprocess.PIPE); n=0
        with ProcessPoolExecutor(int(os.environ.get('JOBS',4))) as ex:
            for j in ex.map(draw,range(a,b),chunksize=4): p.stdin.write(cv2.cvtColor(cv2.imdecode(j,1),cv2.COLOR_BGR2RGB).tobytes()); n+=1
        p.stdin.close(); p.wait(); print(n,'pictures',n/30,'s')
