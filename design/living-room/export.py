"""Writes the living room for the site: the geometry and the light of each vertex
in room.bin, the light of the large surfaces in pictures.

The format is described where it is read, in site/src/scene/roomFile.ts."""

import gzip
import json

import numpy as np
from denoise import denoise
from kit import *
from PIL import Image

# Before the scene is opened: denoising starts Blender from an empty file.
pictures = {
    name: np.maximum(denoise(np.nan_to_num(np.load(LIGHT / f"{name}.npy")), str(LIGHT / "t")), 0)
    for name in ("LM_room", "LM_tv", "SL_room", "SL_tv")
}
bpy.ops.wm.open_mainfile(filepath=str(WORK / "ready.blend"))
objects = bpy.data.objects


def light(name):
    return np.nan_to_num(np.maximum(np.load(LIGHT / f"{name}.npy"), 0))


def ceiling(values, percentile):
    return float(max(np.percentile(values, percentile), 1e-3))


def overall(source):
    values = [light(f"VX_{source}").ravel(), pictures[f"LM_{source}"].reshape(-1)[::7]]
    return ceiling(np.concatenate(values), 99.8)


scales = dict(
    room=overall("room"),
    tv=overall("tv"),
    wallRoom=ceiling(pictures["SL_room"], 99.9),
    wallTv=ceiling(pictures["SL_tv"], 99.9),
)


def save_picture(name, scale):
    a = np.sqrt(np.clip(pictures[name] / scale, 0, 1))
    # A little noise, so that slow gradients do not show steps.
    a = a + (np.random.default_rng(1).random(a.shape) - 0.5) / 255
    a = (np.clip(a, 0, 1)[::-1] * 255 + 0.5).astype(np.uint8)
    Image.fromarray(a).save(SITE_ASSETS / f"{name.lower()}.webp", quality=90, method=6)


def describe(m):
    b = m.node_tree.nodes.get("Principled BSDF")
    d = dict(name=m.name)
    if "tex" in m:
        d.update(tex=m["tex"], tint=list(m["tint"]), bump=m["bump"], rmul=m["rmul"])
    if b:
        value = lambda key: b.inputs[key].default_value
        d.update(
            color=list(value("Base Color"))[:3],
            rough=value("Roughness"),
            metal=value("Metallic"),
            emit=list(value("Emission Color"))[:3],
            power=value("Emission Strength"),
        )
    return d


def blend(o, a):
    """Melts the noise of a vertex into its neighbors, except where light really changes."""
    edges = np.empty(len(o.data.edges) * 2, np.int32)
    o.data.edges.foreach_get("vertices", edges)
    p, q = edges.reshape(-1, 2).T
    for _ in range(2):
        d = np.abs(np.sqrt(a[p]) - np.sqrt(a[q])).mean(1)
        w = np.exp(-((d / 0.12) ** 2))[:, None]
        total, weight = a * 1.0, np.ones((len(a), 1))
        np.add.at(total, p, a[q] * w)
        np.add.at(total, q, a[p] * w)
        np.add.at(weight, p, w)
        np.add.at(weight, q, w)
        a = total / weight
    return a


def to_bytes(a, scale):
    return np.round(np.sqrt(np.clip(a / scale, 0, 1)) * 255)


def octahedral(n):
    """A direction on two numbers."""
    o = n / np.maximum(np.abs(n).sum(1, keepdims=True), 1e-9)
    xy = o[:, :2].copy()
    below = o[:, 2] < 0
    sign = np.where(o[:, :2] >= 0, 1, -1)
    xy[below] = ((1 - np.abs(o[:, 1::-1])) * sign)[below]
    return xy


def split(a, width):
    return b"".join(((a >> (8 * k)) & 255).astype(np.uint8).tobytes() for k in range(width))


def zigzag(column, width):
    d = np.diff(column, prepend=0)
    # Modulo 256, a difference of color always holds in one byte.
    if width == 1:
        d = (d + 128) % 256 - 128
    return split(np.where(d >= 0, d * 2, -d * 2 - 1).astype(np.uint32), width)


blobs, parts, position = [], [], 0


def add_part(kind, m, p, n, uv, key, unwrap, colors):
    global position
    low = p.min(0)
    step = np.maximum(np.maximum(p.max(0) - low, 1e-4) / 65535, 1e-4)
    uv = uv - np.floor(uv.mean(0))
    uv_step = float(max(np.abs(uv).max() / 32767, 1 / 8192))
    columns = [np.round((p - low) / step), np.round(octahedral(n) * 2047), np.round(uv / uv_step)]
    widths = [2] * 7
    if keyed := bool(key.any()):
        columns.append(np.round(key[:, :1] * 65535))
        widths.append(2)
    if kind in ("LM", "SL"):
        columns.append(np.round(np.clip(unwrap, 0, 1) * 65535))
        widths += [2] * 2
    if kind == "VX":
        columns.append(colors)
        widths += [1] * 6
    rows, index = np.unique(np.concatenate(columns, 1).astype(np.int64), axis=0, return_inverse=True)
    t = index.reshape(-1, 3)
    flat = (t[:, 0] == t[:, 1]) | (t[:, 1] == t[:, 2]) | (t[:, 0] == t[:, 2])
    index = t[~flat].ravel()

    # In order of first use, neighbors stay neighbors and the file packs better.
    first = np.full(len(rows), 1 << 40)
    np.minimum.at(first, index, np.arange(len(index)))
    order = np.argsort(first)
    order = order[first[order] < 1 << 40]
    place = np.zeros(len(rows), np.int64)
    place[order] = np.arange(len(order))
    rows, index = rows[order], place[index]

    # An index is written as its distance to the next vertex never seen.
    unseen = np.concatenate([[0], np.maximum.accumulate(index)[:-1] + 1])
    index_width = 3 if len(rows) > 65535 else 2
    for c, width in enumerate(widths):
        if width == 2 and (np.abs(np.diff(rows[:, c], prepend=0)) > 32767).any():
            widths[c] = 3
    blob = b"".join(zigzag(rows[:, c], w) for c, w in enumerate(widths))
    blob += split((unseen - index).astype(np.uint32), index_width)
    blobs.append(blob)
    parts.append(
        dict(
            kind=kind,
            material=describe(m),
            vertices=len(rows),
            indices=len(index),
            start=position,
            widths=widths,
            indexWidth=index_width,
            keyed=keyed,
            low=[round(float(v), 6) for v in low],
            step=step.tolist(),
            uvStep=uv_step,
        )
    )
    position += len(blob)


def read_all(items, name, size, kind=np.float32):
    a = np.empty(len(items) * size, kind)
    items.foreach_get(name, a)
    return a.reshape(-1, size)


def add_mesh(o, kind, room=None, tv=None):
    me = o.data
    me.calc_loop_triangles()
    world = np.array(o.matrix_world)
    to_site = lambda v: np.stack([v[:, 0], v[:, 2], -v[:, 1]], 1)
    points = to_site(read_all(me.vertices, "co", 3) @ world[:3, :3].T + world[:3, 3])
    normals = read_all(me.corner_normals, "vector", 3) @ np.linalg.inv(world[:3, :3])
    normals = to_site(normals / np.maximum(np.linalg.norm(normals, axis=1, keepdims=True), 1e-9))
    vertex = read_all(me.loops, "vertex_index", 1, np.int32).ravel()
    loops = read_all(me.loop_triangles, "loops", 3, np.int32)
    material = read_all(me.loop_triangles, "material_index", 1, np.int32).ravel()

    def uv(name):
        if name not in me.uv_layers:
            return np.zeros((len(me.loops), 2), np.float32)
        return read_all(me.uv_layers[name].data, "uv", 2)

    texture, unwrap, key = uv("UVMap"), uv("UV2"), uv("KEY")
    for i, m in enumerate(me.materials):
        corners = loops[material == i].ravel()
        if not len(corners):
            continue
        u = texture[corners]
        if m.get("tex"):
            c, s = math.cos(m["rot"]), math.sin(m["rot"])
            u = u / m["scale"] @ np.array([[c, s], [-s, c]], np.float32)
        v = vertex[corners]
        colors = None
        if kind == "VX":
            colors = np.concatenate([to_bytes(room[v], scales["room"]), to_bytes(tv[v], scales["tv"])], 1)
        add_part(kind, m, points[v], normals[corners], u, key[corners], unwrap[corners], colors)


add_mesh(objects["LM"], "LM")
add_mesh(objects["slats"], "SL")
rest = objects["VX"]
add_mesh(rest, "VX", blend(rest, light("VX_room")), blend(rest, light("VX_tv")))
add_mesh(objects["MOUSE"], "VX", light("MOUSE_room"), light("MOUSE_tv"))
parts[-1]["node"] = "mouse"
for o in objects:
    if o.type == "MESH" and o.name.startswith(("con_led", "flame", "ring")):
        add_mesh(o, "EM")

head = json.dumps(dict(scales=scales, parts=parts), separators=(",", ":")).encode()
packed = gzip.compress(np.uint32(len(head)).tobytes() + head + b"".join(blobs), 9, mtime=0)
(SITE_ASSETS / "room.bin").write_bytes(packed)
save_picture("LM_room", scales["room"])
save_picture("LM_tv", scales["tv"])
save_picture("SL_room", scales["wallRoom"])
save_picture("SL_tv", scales["wallTv"])
print("room.bin:", sum(p["vertices"] for p in parts), "vertices,", len(packed) // 1024, "KB")
