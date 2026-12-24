# Draws the forge of the Endless Library as pictures to stand behind the previews of its numbers: out/ui/back-<size>.jpg.
#   python3 tools/ui/backs.py      (needs dist/library.rbxl, a copy of dist/game.rbxl)
import json, subprocess, os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
sizes={'phone':(1624,750),'small':(1334,750),'desktop':(1280,720),'tablet':(1024,768),'studio':(1362,460)}
for n,(w,h) in sizes.items():
    k=min(1.45,max(1,1.9/(w/h)))
    plan={"win":{"kind":"beast","id":"hollowstag","isNew":True,"rank":"S"},"loot":["feather","feather","gem","frostTear","frostTear"],"source":"forge","forge":"usual","lean":"fire","factor":1.1,"short":True,"size":[w,h],"labels":False,"columns":1,"shots":[{"at":["melt",0.03],"cam":[0,21.5,-25.5*k,0,4.6,-1.4,44]}]}
    json.dump(plan,open(f'/tmp/b-{n}.json','w'))
    subprocess.run(['tools/bin/lune','run','tools/library/play','--',f'/tmp/b-{n}.json',f'/tmp/b-{n}-s.json'],check=True,stdout=subprocess.DEVNULL)
    s=json.load(open(f'/tmp/b-{n}-s.json'))
    for f in s['frames']: f['ui']=[]
    s['cells'][0]['label']=''
    json.dump(s,open(f'/tmp/b-{n}-s.json','w'))
ps=[subprocess.Popen(['node','tools/library/shoot.js',f'/tmp/b-{n}-s.json',f'out/ui/back-{n}.jpg'],stdout=subprocess.DEVNULL) for n in sizes]
for p in ps: p.wait()
