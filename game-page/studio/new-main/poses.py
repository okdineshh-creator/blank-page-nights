# puts my own still poses into the build tree (never into the game): run after build.sh, before rojo builds again
import re,sys,json
T="/tmp/bl/tree/src/shared/"
def clip(name,keys):  # keys: bone -> [rx,ry,rz] or [rx,ry,rz,{x=..}]
    r=[]
    for b,k in keys.items():
        ex="".join(f", {a} = {v}" for a,v in (k[3].items() if len(k)>3 else []))
        r.append(f"{b} = {{ {{ 0, {k[0]}, {k[1]}, {k[2]}{ex} }} }}")
    return f'\ts:clip("{name}", {{ length = 9, hold = true, fade = 0, keys = {{ {", ".join(r)} }} }})\n'
def put(path,anchor,name,keys,line=None):  # line: a whole line of Luau of its own
    s=open(T+path).read(); mark=f"--POSTER {name}\n"
    s=re.sub(re.escape(mark)+r"[^\n]*\n","",s)
    assert anchor in s,(path,anchor); s=s.replace(anchor,mark+('\t'+line+'\n' if line else clip(name,keys))+anchor,1); open(T+path,"w").write(s)
P=json.load(open("/root/gp/new/poses.json"))
for p in P: put(*p)
# only for the picture: from the front the horns end in a round stump, because their points lie behind; here the points stand up
f=T+"Looks/Beasts/frostmaul.luau"; s=open(f).read(); HORN=json.load(open("/root/gp/new/horn.json"))
s,n=re.subn(r"\{ \{ k \* 0\.54, 0\.54, -0\.32, 0\.42 \}, \{[^}]*\}, \{[^}]*\} \},\n(\s*)\d+,",lambda m:"{ { k * 0.54, 0.54, -0.32, 0.42 }, { k * %s, %s, %s, %s }, { k * %s, %s, %s, %s } },\n"%(*HORN["mid"],*HORN["tip"])+m.group(1)+str(HORN["n"])+",",s); assert n==1; open(f,"w").write(s)
print(len(P),"poses, horns set")
