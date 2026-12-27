"""The textures of the site, at the size it shows them."""

import numpy as np
from PIL import Image
from kit import MODELS, SITE_ASSETS, TEXTURES, WORK


def save(p, n, size, q=80, mode="RGB"):
    Image.open(p).convert(mode).resize((size, size), Image.LANCZOS).save(
        SITE_ASSETS / f"{n}.webp", quality=q, method=6
    )


for k, s, r in (
    ("herringbone_parquet", 1280, 1),
    ("plastered_wall_04", 768, 0),
    ("smoked_walnut_veneer", 1024, 1),
    ("poly_wool_herringbone", 768, 0),
    ("rough_linen", 640, 0),
    ("fabric_leather_01", 512, 0),
):
    save(TEXTURES / f"{k}_diff.jpg", k, s)
    save(TEXTURES / f"{k}_nor.jpg", k + "_n", s, 84)
    if r:
        save(TEXTURES / f"{k}_rough.jpg", k + "_r", s // 2, 76)


def find(k, w):
    return next(f for f in sorted((MODELS / k / "textures").iterdir()) if all(x in f.name for x in w))


save(find("mid_century_lounge_chair", ["diff"]), "chair", 1024)
save(find("mid_century_lounge_chair", ["nor"]), "chair_n", 1024, 84)
save(find("mid_century_lounge_chair", ["arm"]), "chair_r", 512, 78)
save(find("potted_plant_02", ["pot_diff"]), "pot", 768)
save(find("potted_plant_02", ["pot_nor"]), "pot_n", 512, 84)
save(find("potted_plant_02", ["leaves", "diff"]), "leaves", 1024, 82, "RGBA")
save(find("wooden_bowl_01", ["diff"]), "bowl", 512)
# The city, and the city out of focus: every light becomes a disc.
c = Image.open(WORK / "city.jpg").convert("RGB")
c.save(SITE_ASSETS / "city.webp", quality=82, method=6)
c = c.resize((1408, 416), Image.LANCZOS)
a = (np.asarray(c) / 255.0) ** 2.2
a = a + 3 * np.maximum(a - 0.3, 0) * a
h, w = a.shape[:2]
R = 11
y, x = np.mgrid[-h // 2 : h - h // 2, -w // 2 : w - w // 2]
d = np.hypot(x, y)
k = np.clip(R + 0.5 - d, 0, 1) * (0.8 + 0.35 * (d / R) ** 4 * (d < R + 1))
k /= k.sum()
K = np.fft.rfft2(np.fft.ifftshift(k))
b = np.stack([np.fft.irfft2(np.fft.rfft2(a[:, :, i]) * K, s=(h, w)) for i in range(3)], 2)
b = np.clip(b * 1.1, 0, 1) ** (1 / 2.2)
Image.fromarray((b * 255).astype(np.uint8)).save(SITE_ASSETS / "city_soft.webp", quality=84, method=6)
