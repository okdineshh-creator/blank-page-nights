# puts the logo on a picture.  put.py in.png logo.png out.png cx cy width
import sys; from PIL import Image
im=Image.open(sys.argv[1]).convert("RGB"); lg=Image.open(sys.argv[2]).convert("RGBA"); lg=lg.crop(lg.getchannel("A").point(lambda v:255 if v>200 else 0).getbbox() if len(sys.argv)<8 else lg.getbbox()); full=Image.open(sys.argv[2]).convert("RGBA"); box=full.getchannel("A").point(lambda v:255 if v>200 else 0).getbbox()
cx,cy,w=[float(v) for v in sys.argv[4:7]]; k=w*im.width/(box[2]-box[0]); full=full.resize((round(full.width*k),round(full.height*k)),Image.LANCZOS); x=round(cx*im.width-(box[0]+box[2])/2*k); y=round(cy*im.height-(box[1]+box[3])/2*k)
im.paste(full,(x,y),full); im.save(sys.argv[3],quality=92); print("logo covers x %.3f to %.3f, y %.3f to %.3f"%((x+box[0]*k)/im.width,(x+box[2]*k)/im.width,(y+box[1]*k)/im.height,(y+box[3]*k)/im.height))
