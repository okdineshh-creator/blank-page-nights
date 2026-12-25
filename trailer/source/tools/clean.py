"""clean.py scene.json clean.json : takes the screen (Skip, ranks, names, bars) out of a scene of the Endless Library, only full white or black sheets stay"""
import json,sys
s=json.load(open(sys.argv[1])); t={}
for f in s['frames']:
    f['ui']=[u for u in f.get('ui',[]) if u.get('k')=='box' and u['w']>600 and u['h']>300]
    for u in f['ui']: t[u['c']]=t.get(u['c'],0)+1
print(len(s['frames']),'frames; sheets',t); json.dump(s,open(sys.argv[2],'w'),separators=(',',':'))
