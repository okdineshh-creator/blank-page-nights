import sys; sys.path.insert(0,'/home/claude/trailer/tools')
from shotlib import *
for i,(a,l) in enumerate([('chimewick',None),('paperwood','evening'),('kilnDeep',None),('saltstair','evening'),('kiteReach',None),('mirrorwinter','evening')]): save('f_'+a,fly(a,i,light=l))
K=lambda *k,**o: dict(keys=list(k),sway=.4,**o)
