#!/bin/bash
# Paints Inferno again (needs python3 with numpy, opencv-python-headless, numba, pillow; about a minute) and packs its parts into ../art.webp
cd "$(dirname "$0")"; export NUMBA_NUM_THREADS=1 OMP_NUM_THREADS=1; O=$(mktemp -d)/
(python3 art.py 1080 $O back x) & (python3 art.py 1080 $O mount x) & (python3 art.py 1080 $O front x) & (for k in mass column spill mist; do python3 art.py 1080 $O $k x; done) & wait
python3 art.py 1080 $O none && python3 pack.py $O ../art.webp 92 && rm -f o_all.png o_wide.png
