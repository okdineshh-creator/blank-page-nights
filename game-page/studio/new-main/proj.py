# where the bones of a posed scene are in the picture (0 to 1, from the top left), and how each face looks at the camera
import json,sys,math,numpy as np
for name in sys.argv[1:]:
    S=json.load(open(f"/root/gp/out/{name}.scene.json")); f=S["frames"][0]; c=f["cam"]; e,l=np.array(c["p"],float),np.array(c["l"],float)
    F=l-e; F/=np.linalg.norm(F); R=np.cross(F,[0,1,0]); R/=np.linalg.norm(R); U=np.cross(R,F); r=math.radians(c.get("roll",0)); R,U=R*math.cos(r)+U*math.sin(r),U*math.cos(r)-R*math.sin(r); t=math.tan(math.radians(c["f"])/2)
    B=np.array(S["base"],float); BM=B[3:12].reshape(3,3)
    for i,th in enumerate(S["things"]):
        o=[]
        for b in ("Head","Jaw","WristR","WristL","HandR","HandL","Chest"):
            if th["kind"]=="Grimoires" and b!="Head": continue
            if th["kind"]=="man" and b in("HandR","HandL","Jaw"): continue
            if th["kind"]=="Beasts" and b.startswith("Wrist"): continue
            q=np.array(th["bones"][b],float); p=q[:3]; M=q[3:12].reshape(3,3)
            if b.startswith("Hand"): p=p+M@np.array([0,-.63,-.24])*th["scale"]
            if b.startswith("Wrist"): p=p+M@np.array([0,-.5,0])*th["scale"]
            v=p-e; z=v@F; x,y=.5+v@R/z/t/(16/9)/2,.5-v@U/z/t/2; s=f"{b} x{x:.2f} y{y:.2f} far{z:.1f} at{np.round(BM.T@(p-B[:3]),1).tolist()}"
            if b=="Head":
                d=M.T@(e-p); s+=f" [camera seen from the face: yaw {math.degrees(math.atan2(d[0],-d[2])):.0f} pitch {math.degrees(math.atan2(d[1],math.hypot(d[0],d[2]))):.0f}]"
            o.append(s)
        print(name,th["kind"],"|".join(o))
