# finds joint angles that put hands and faces where they should be in the picture
import json,math,numpy as np
from scipy.optimize import minimize
def E(a):  # rx ry rz in degrees, as the game turns its bones (y, then x, then z)
    x,y,z=np.radians(a); cx,sx,cy,sy,cz,sz=math.cos(x),math.sin(x),math.cos(y),math.sin(y),math.cos(z),math.sin(z)
    return np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])@np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])@np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])
MAN={"Hips":(None,(0,2.2,0)),"Waist":("Hips",(0,.2,0)),"Chest":("Waist",(0,.8,0)),"Neck":("Chest",(0,.8,0)),"Head":("Neck",(0,.6,0))}
OGRE={"Body":(None,(0,1.81,.42)),"Chest":("Body",(0,1.03,-.44),(-8,0,0)),"Head":("Chest",(0,.66,-.91))}
for k,s in ((1,"R"),(-1,"L")):
    MAN.update({"Shoulder"+s:("Chest",(k*1,.563,0)),"Arm"+s:("Shoulder"+s,(k*.5,-.394,0)),"Elbow"+s:("Arm"+s,(0,-.334,0)),"Fore"+s:("Elbow"+s,(0,-.259,0)),"Wrist"+s:("Fore"+s,(0,-.5,0))})
    OGRE.update({"Arm"+s:("Chest",(k*1.54,.27,0)),"Hand"+s:("Arm"+s,(k*.66,-1.37,-.4))})
def fk(tree,pose,at,turn,scale):
    out={}
    for b,row in tree.items():
        M,P=(E((0,turn,0)),np.array(at,float)) if row[0] is None else out[row[0]]
        o=np.array(row[1],float)*scale; Q=M@(E(row[2]) if len(row)>2 else np.eye(3))@E(pose.get(b,(0,0,0))); out[b]=(Q,P+M@o)
    return out
class Cam:
    def __init__(s,cam,aspect=16/9):
        s.e,l=np.array(cam["p"],float),np.array(cam["l"],float); F=l-s.e; s.F=F/np.linalg.norm(F); R=np.cross(s.F,[0,1,0]); R/=np.linalg.norm(R); U=np.cross(R,s.F); r=math.radians(cam.get("roll",0)); s.R,s.U=R*math.cos(r)+U*math.sin(r),U*math.cos(r)-R*math.sin(r); s.t=math.tan(math.radians(cam["f"])/2); s.a=aspect
    def see(s,p): v=p-s.e; z=v@s.F; return .5+v@s.R/z/s.t/s.a/2,.5-v@s.U/z/s.t/2,z
    def face(s,M,p): d=M.T@(s.e-p); return math.degrees(math.atan2(d[0],-d[2])),math.degrees(math.atan2(d[1],math.hypot(d[0],d[2])))
def solve(tree,pose,free,place,goals,cam,keep=.0006,extra={"Wrist":(0,-.5,0),"Hand":(0,-.63,-.24)}):
    # free: {bone: (use rx, ry, rz)}; goals: (bone, (x, y, far), weight) or (bone, ("face", yaw, pitch), weight)
    c=Cam(cam); names=[(b,i) for b,u in free.items() for i in range(3) if u[i]]; x0=np.array([pose.get(b,(0,0,0))[i] for b,i in names],float)
    def full(x):
        q={b:list(v) for b,v in pose.items()}
        for (b,i),v in zip(names,x): q.setdefault(b,[0,0,0])[i]=v
        return q
    def cost(x):
        f=fk(tree,full(x),*place); r=keep*np.sum((x-x0)**2)/100
        for b,g,w in goals:
            M,p=f[b]
            if g[0]=="face": y,q=c.face(M,p); r+=w*(((y-g[1])/30)**2+((q-g[2])/30)**2)
            elif g[0]=="dir": r+=w*np.sum((M@np.array(g[1],float)-np.array(g[2],float)/np.linalg.norm(g[2]))**2)
            else:
                for k,o in extra.items():
                    if b.startswith(k): p=p+M@np.array(o)*place[2]
                s=c.see(p); r+=w*((s[0]-g[0])**2*3+(s[1]-g[1])**2+((s[2]-g[2])/12)**2)
        return r
    best=min((minimize(cost,x0+np.random.default_rng(k).normal(size=len(x0))*(0 if k==0 else 12),method="Powell",options=dict(maxiter=4000,xtol=1e-2,ftol=1e-7)) for k in range(4)),key=lambda m:m.fun)
    q=full(best.x); return {b:[round(v,1) for v in a] for b,a in q.items()},best.fun
if __name__=="__main__":  # does it agree with the game?
    S=json.load(open("/root/gp/out/s_0.scene.json")); B=np.array(S["base"],float); BM=B[3:12].reshape(3,3)
    P={n[2]:n[3] for n in json.load(open("/root/gp/new/poses.json"))}
    for i,tree,pose,pl in ((0,MAN,P["hero1"],((2.0,-.2,-1.5),-6,1)),(2,OGRE,P["p1"],((-2.2,-1.7,2.1),-4,2.1))):
        f=fk(tree,pose,*pl)
        for b in f:
            if b not in S["things"][i]["bones"]: continue
            q=np.array(S["things"][i]["bones"][b],float); p=BM.T@(q[:3]-B[:3]); M=BM.T@q[3:12].reshape(3,3); print(b,np.round(f[b][1],2),np.round(p,2),"turned apart",round(math.degrees(math.acos(min(1,(np.trace(M.T@f[b][0])-1)/2))),1))
