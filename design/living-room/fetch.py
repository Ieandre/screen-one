"""Downloads the models and textures from Poly Haven (CC0) into build/."""

import json
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.request import Request, urlopen

HERE = Path(__file__).resolve().parent / "build"
MODELS = (
    "ceramic_vase_01",
    "ceramic_vase_03",
    "ceramic_vase_04",
    "hanging_picture_frame_01",
    "mid_century_lounge_chair",
    "potted_plant_02",
    "wooden_bowl_01",
)
TEXTURES = (
    "fabric_leather_01",
    "herringbone_parquet",
    "plastered_wall_04",
    "poly_wool_herringbone",
    "rough_linen",
    "smoked_walnut_veneer",
)
MAPS = (("Diffuse", "diff"), ("nor_gl", "nor"), ("Rough", "rough"))


def read(url: str) -> bytes:
    request = Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urlopen(request, timeout=60) as response:
        return response.read()


def save(url: str, folder: Path, name: str) -> None:
    path = (folder / name).resolve()
    if not path.is_relative_to(folder.resolve()):
        raise ValueError(f"{name} leaves its folder")
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(read(url))


def files(asset: str) -> dict:
    return json.loads(read(f"https://api.polyhaven.com/files/{asset}"))


def model(name: str) -> None:
    gltf = files(name)["gltf"]["2k"]["gltf"]
    folder = HERE / "models" / name
    save(gltf["url"], folder, "model.gltf")
    for path, file in gltf["include"].items():
        save(file["url"], folder, path)


def texture(name: str) -> None:
    maps = files(name)
    for source, short in MAPS:
        save(maps[source]["2k"]["jpg"]["url"], HERE / "textures", f"{name}_{short}.jpg")


with ThreadPoolExecutor(6) as pool:
    jobs = [pool.submit(model, name) for name in MODELS]
    jobs += [pool.submit(texture, name) for name in TEXTURES]
    for job in jobs:
        job.result()
