# used.py <Kind> <id>: bones of the model and whether the kept clips and aura name them
import re,sys,os
kind,i=sys.argv[1:3]
t=open(os.path.expanduser(f"~/bpn/src/shared/Looks/{kind}/{i}.luau")).read()
c=t.index("s:clip("); m=re.search(r"\n[^\n]*(─+ (clips|animation|poses)[^\n]*)\n",t)
cut=m.start() if m else t.rfind("\n\n",0,c)
head,rest=t[:cut],t[cut:]
names=[]
for b in re.findall(r's:bone\(("[^,]+?),|s:chain\(("[^,]+?),',head): names.append((b[0] or b[1]).strip())
out=[]
for n in names:
    k=n.replace('"','').replace(' .. L','').replace(' .. i','').strip()
    out.append(("" if re.search(k,rest) else "-")+n.replace('"',''))
print(i,":",", ".join(out))
up=re.findall(r'^local [A-Z][^\n]*',t,re.M); print("   top:"," | ".join(x[:150] for x in up))
loc=set(re.findall(r'^\tlocal (\w+)',head,re.M)); print("   locals kept part needs:",[l for l in loc if re.search(r'\b'+l+r'\b',rest)])
