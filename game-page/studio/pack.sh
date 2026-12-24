#!/bin/bash
# pack.sh : the finished pictures under their final names, with a check of size and weight, and the overview boards
D=/mnt/project-files/game-page; P=/tmp/bl/venv/bin/python; F=~/gp/out/final; cd ~/gp
$P - <<'Q'
from PIL import Image
import os
F="/root/gp/out/final/"; D="/mnt/project-files/game-page/"; bad=0
for src,dst,size in (("call","thumbnail-1-the-call",(1920,1080)),("boss","thumbnail-2-the-boss",(1920,1080)),("ranks","thumbnail-3-the-four",(1920,1080)),("leap","thumbnail-4-the-leap",(1920,1080)),("frost","thumbnail-5-the-aurora",(1920,1080)),("i_hound","icon-1-ember-hound",(1024,1024)),("i_wyrm","icon-2-duskwyrm",(1024,1024))):
    f=F+src+".png"
    if not os.path.exists(f): print("MISSING",src); bad+=1; continue
    im=Image.open(f); im.load(); out=D+dst+".png"; ok=im.size==size and im.mode=="RGB"; im.save(out); kb=os.path.getsize(out)//1024; ok=ok and kb<2900; bad+=not ok; print("ok " if ok else "BAD",dst,im.size,im.mode,kb,"KB")
print("all good" if not bad else f"{bad} problems")
Q
