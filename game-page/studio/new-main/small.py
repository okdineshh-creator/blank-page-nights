# my picture beside the thumbnails of the biggest games, at the sizes of a phone.  small.py mine.jpg out.jpg
import sys,glob
from PIL import Image,ImageDraw
mine=Image.open(sys.argv[1]).convert("RGB"); W=mine.size[0]; mine=mine.crop((0,0,W,W*9//16))
o=[Image.open(f).convert("RGB") for f in [f"/root/gp/new/look/t_{n}.png" for n in ("blox","calamity","ascendia","shinobi","incursions","grimera","ours")]]
s=Image.new("RGB",(4*330+10,2*195+150),(25,27,31)); d=ImageDraw.Draw(s); L=o[:]; L.insert(1,mine)
for i,m in enumerate(L[:8]): s.paste(m.resize((320,180),Image.LANCZOS),(10+(i%4)*330,8+(i//4)*192))
for i,w in enumerate((200,150,110)): s.paste(mine.resize((w,w*9//16),Image.LANCZOS),(10+i*220,2*192+20))
for i,m in enumerate(o[:3]): s.paste(m.resize((200,112),Image.LANCZOS),(650+i*215,2*192+20))
s.save(sys.argv[2],quality=93); print(s.size)
