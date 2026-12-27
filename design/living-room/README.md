# Living room

The living room of the [website](../../site), modelled and lit in Blender.
These scripts write every file of `site/src/scene/assets/`: the geometry
(`room.bin`), the light baked on it (`lm_*`, `sl_*`), the textures and the city
behind the window.

## Rebuild it

With Python 3.13 and a graphics card, in a virtual environment:

```sh
pip install bpy==5.3.1 pillow numpy
./build.sh
```

Everything intermediate goes to `build/`, which is not versioned. The light is
the long part, about ten minutes on a recent Mac. `build.sh` lists the steps:
after a change, run again only from the step it touches.

| Script | What it does |
|---|---|
| `fetch.py` | Downloads the models and textures |
| `city.py` | Renders the city at night |
| `scene.py` | Builds the room, its furniture and its lights |
| `bake.py` | Computes the light: the lamps and the city, then the TV alone |
| `export.py` | Writes `room.bin` and the pictures of light |
| `textures.py` | Writes the textures at the size the site shows them |

`kit.py` holds the tools they share, and `denoise.py` cleans the light.

The TV is baked apart, its left, middle and right thirds in red, green and
blue: the site multiplies each by the colors of the picture on the screen, so
the room follows it live.

## Sources

The armchair, the plant, the vases, the bowl, the frames and the textures are
from [Poly Haven](https://polyhaven.com), under CC0. The rest is built by
`scene.py`. The screens of the two computers are the screenshots of
`docs/readme/screenshots/`.
