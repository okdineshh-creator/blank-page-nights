import json
SH="text-shadow:0 0 2px #000,0 3px 0 rgba(0,0,0,.55),0 6px 26px rgba(0,0,0,.75),0 0 60px rgba(0,0,0,.45);"
def cap(id,text,y=842,size=118,frames=60,mode='rise',extra='',gap=.9): return dict(id=id,y=700,h=380,frames=frames,origin='50% 84%',lines=[dict(text=text,css=f"top:{y}px;font:600 {size}px/1.2 Grenze;letter-spacing:.012em;{SH}{extra}",mode=mode,gap=gap,dur=6)])
L=[cap('forge_a_beast','Forge a Beast'),cap('choose','Choose your grimoire'),cap('forge','Forge your beast'),cap('unleash','Unleash it'),cap('lands','Six lands'),cap('bosses','Twelve bosses'),cap('walls','Break every barrier'),cap('train','Train harder'),
 dict(id='devil',y=380,h=320,frames=90,grow=.0010,origin='50% 50%',lines=[dict(text='The devil heard you',css="top:452px;font:600 150px/1.2 Grenze;letter-spacing:.03em;color:#f3eef0;text-shadow:0 0 34px rgba(255,20,45,.35),0 0 4px rgba(255,255,255,.35);",mode='ink',gap=2.0,dur=9)]),
 dict(id='coming',y=380,h=320,frames=60,grow=.0014,origin='50% 50%',lines=[dict(text='They are coming',css="top:452px;font:600 150px/1.2 Grenze;letter-spacing:.03em;color:#fff;text-shadow:0 0 34px rgba(255,20,45,.6),0 0 4px rgba(255,255,255,.4);",mode='slam',gap=.6,dur=5)])]
json.dump(L,open('/home/claude/trailer/words/list.json','w'))
