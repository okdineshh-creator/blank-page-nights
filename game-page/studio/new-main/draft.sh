#!/bin/bash
# draft.sh variants.json : pose, draft at 1280x720 with the logo -> new/sk/s_logo.jpg, and beside big games -> new/sk/small.jpg
cd ~/gp && /tmp/bl/venv/bin/python new/dev.py $1 | cut -c1-60 && (time SPP=${SPP:-12} NOISE=.12 J=1 /tmp/bl/venv/bin/python new/sketch.py new/dev.json new/sk/d3.jpg 1280 720 1 s) 2>&1 | grep -v "^$\|user\|sys"
/tmp/bl/venv/bin/python new/logo/put.py new/sk/s_0.png new/logo/a.png new/sk/s_logo.png .515 .735 .335
python3 new/small.py new/sk/s_logo.png new/sk/small.jpg; python3 -c "
from PIL import Image
Image.open('/root/gp/new/sk/s_logo.png').convert('RGB').save('/root/gp/new/sk/s_logo.jpg',quality=90)"
