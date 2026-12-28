import json,sys
c=json.load(open('specs/c_09.json')); h=json.load(open('specs/hook.json'))
def make(name,man_at,man_turn,book_at,book_turn,bs,bx,bz,bturn,clip,t,cams,book_scale=1.0):
    man=dict([x for x in c['things'] if x['kind']=='man'][0]); book=dict([x for x in c['things'] if x['kind']=='Grimoires'][0]); beast=dict([x for x in h['things'] if x['kind']=='Beasts'][0])
    beast.pop('path',None); beast.pop('watch',None)
    man.update(rank=9,clan='lanternMoths',at=man_at,turn=man_turn); book.update(at=book_at,turn=book_turn,scale=book_scale)
    beast.update(at=[bx,0,bz],turn=bturn,scale=bs,play=[[t,clip]],watch=[2,6,-16])
    s=dict(c); s['lead']=2.4; s['norings']=0.5; s['things']=[man,book,beast]; s['frames']=len(cams); s['speed']=[[0,0.02]]; s['t0']=0
    s['cam']={'sway':0,'keys':[{'n':i,'cut':True,'p':p,'l':l,'f':f,'r':r} for i,(p,l,f,r) in enumerate(cams)]}
    s['dof']=[{'n':0,'at':{'on':1,'bone':'Head'},'power':0.3,'most':7}]; s['shutter']=0; s['lamps']=7; s['shadow']=60
    json.dump(s,open(f'specs/{name}.json','w'))
