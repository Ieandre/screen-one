#!/bin/sh
# Rebuilds every file of site/src/scene/assets/ from nothing.
set -e
cd "$(dirname "$0")"

python fetch.py
python city.py
python scene.py
python bake.py prep
python bake.py room 96 VX,SL
python bake.py tv 96 VX,SL
python bake.py room 160 LM
python bake.py tv 128 LM
python export.py
python textures.py
