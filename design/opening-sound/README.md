# The sound of the opening

`make_opening_sound.py` makes the two recordings of `app/assets/sounds/`, from
real instruments: the [VSCO 2 Community Edition](https://github.com/sgossner/VSCO-2-CE)
orchestra, in the public domain (CC0 1.0). It downloads the takes it needs, about
60 MB, into the folder it is given.

```sh
python3 -m venv venv && venv/bin/pip install numpy==2.0.2 scipy==1.13.1
venv/bin/python design/opening-sound/make_opening_sound.py takes app/assets/sounds
```

- `opening_breath.wav`: a touch of harp and cymbal as the name comes out, then a
  rise that closes just before the logo can leave (0.7 s).
- `opening_hit.wav`: the hit, as the logo leaves.

Both are heard 20 ms after the start of their file: `openingCueAttack` in
`app/lib/device/data/opening_sound.dart` says the same, and a test checks it.
They share one gain, so that the breath keeps its place under the hit: -18 LUFS
at the loudest.
