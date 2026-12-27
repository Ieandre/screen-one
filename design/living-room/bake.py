"""Bakes the light of the living room.

bake.py prep                    joins the objects and unfolds them, once
bake.py room <samples> <what>   the lamps and the city
bake.py tv <samples> <what>     the TV alone, its left, middle and right thirds
                                in red, green and blue
<what>: LM (large flat surfaces), SL (slats), VX (everything else, per vertex)"""

import sys, time
import numpy as np
from kit import *

step = sys.argv[1]
LIGHT.mkdir(parents=True, exist_ok=True)
LM = (
    "floor",
    "rug",
    "ceil",
    "wall",
    "sill",
    "desk",
    "sidedesk",
    "table_top",
    "con_top",
    "con_body",
    "shelf",
    "deskmat",
    "tv_back",
)
WEIGHT = {
    "floor": 1.15,
    "rug": 1.7,
    "ceil": 0.42,
    "wall": 0.85,
    "sill": 0.5,
    "desk": 3.2,
    "sidedesk": 2.6,
    "table_top": 2.4,
    "con_top": 1.6,
    "con_body": 1.2,
    "shelf": 1.6,
    "deskmat": 3.2,
    "tv_back": 0.5,
}
SKIP = ("screen", "city", "cove", "con_led", "bulb", "flame", "ring", "amb_")
family = lambda n: next((k for k in sorted(LM, key=len, reverse=True) if n.split(".")[0].startswith(k)), None)


def select(objs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]


def join(objs, name):
    for o in objs:
        me = o.data
        for u in list(me.uv_layers):
            if u.name not in ("UVMap", "UV2", "KEY"):
                me.uv_layers.remove(u)
        w = o.matrix_world.copy()
        if me.users > 1:
            o.data = me = me.copy()
        me.transform(w)
        if w.determinant() < 0:
            me.flip_normals()
        o.parent = None
        o.matrix_world = Matrix()
    select(objs)
    bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    o.name = name
    return o


if step == "prep":
    bpy.ops.wm.open_mainfile(filepath=str(WORK / "scene.blend"))
    bpy.context.view_layer.update()

    def thin(o, k):
        select([o])
        m = o.modifiers.new("d", "DECIMATE")
        m.ratio = k
        bpy.ops.object.modifier_apply(modifier="d")

    for o in list(bpy.data.objects):
        if o.type != "MESH":
            continue
        n = o.name
        if n.startswith("potted_plant_02_dirt"):
            thin(o, 0.05)
        elif n.startswith("ceramic"):
            thin(o, 0.35)
        elif n.startswith("wooden_bowl"):
            thin(o, 0.3)
        elif n.startswith("potted_plant_02_pot"):
            thin(o, 0.5)
        elif n.startswith("throw"):
            thin(o, 0.5)
        elif n.startswith(("seat", "back", "rear", "arm", "sofa_deck")):
            thin(o, 0.45)
    M = [o for o in bpy.data.objects if o.type == "MESH"]
    slats = next(o for o in M if o.name == "slats")
    flat = [o for o in M if family(o.name) and o is not slats]
    rest = [
        o for o in M if o is not slats and o not in flat and not o.name.startswith(SKIP) and o.name != "mouse"
    ]
    # The large flat surfaces share one picture of light.
    for o in flat:
        me = o.data
        u = me.uv_layers.new(name="UV2")
        me.uv_layers.active = u
        select([o])
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0)
        bpy.ops.uv.average_islands_scale()
        bpy.ops.object.mode_set(mode="OBJECT")
        # One scale for all, weighted by what the camera sees up close.
        a3 = a2 = 0
        u = me.uv_layers["UV2"].data
        mw = o.matrix_world
        for p in me.polygons:
            v = [mw @ me.vertices[i].co for i in p.vertices]
            q = [u[i].uv for i in p.loop_indices]
            for i in range(1, len(v) - 1):
                a3 += (v[i] - v[0]).cross(v[i + 1] - v[0]).length / 2
                a2 += abs((q[i] - q[0]).cross(q[i + 1] - q[0])) / 2
        k = math.sqrt(a3 / max(a2, 1e-12)) * WEIGHT[family(o.name)] * 0.05
        for l in u:
            l.uv *= k
    F = join(flat, "LM")
    F.data.uv_layers.active = F.data.uv_layers["UV2"]
    select([F])
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(rotate=True, scale=True, margin_method="FRACTION", margin=0.0035)
    bpy.ops.object.mode_set(mode="OBJECT")
    V = join(rest, "VX")
    K = join([bpy.data.objects["mouse"]], "MOUSE")
    print(
        "LM",
        len(F.data.polygons),
        "VX",
        len(V.data.polygons),
        len(V.data.vertices),
        "vertices",
        [m.name for m in V.data.materials],
    )
    bpy.ops.wm.save_as_mainfile(filepath=str(WORK / "ready.blend"))
    sys.exit()

spp = int(sys.argv[2])
what = sys.argv[3].split(",") if len(sys.argv) > 3 else ["LM", "SL", "VX"]
bpy.ops.wm.open_mainfile(filepath=str(WORK / "ready.blend"))
s = bpy.context.scene
use_gpu(s)
s.cycles.max_bounces = 7
s.cycles.diffuse_bounces = 6
s.cycles.sample_clamp_indirect = 6
s.cycles.use_adaptive_sampling = False
mats = bpy.data.materials
if step == "tv":
    for l in bpy.data.lights:
        l.energy = 0
    s.world.node_tree.nodes["Background"].inputs[1].default_value = 0
    for m in mats:
        if not m.use_nodes or "Principled BSDF" not in m.node_tree.nodes:
            continue
        nt = m.node_tree
        b = nt.nodes["Principled BSDF"]
        b.inputs["Emission Strength"].default_value = 0
        i = b.inputs["Base Color"]
        bw = nt.nodes.new("ShaderNodeRGBToBW")
        if i.links:
            nt.links.new(i.links[0].from_socket, bw.inputs[0])
        else:
            bw.inputs[0].default_value = i.default_value[:]
        nt.links.new(bw.outputs[0], i)
    for n, p in (("tv", 5.0), ("ambi", 46.0)):
        nt = mats[n].node_tree
        b = nt.nodes["Principled BSDF"]
        g = nt.nodes.new("ShaderNodeNewGeometry")
        x = nt.nodes.new("ShaderNodeSeparateXYZ")
        mr = nt.nodes.new("ShaderNodeMapRange")
        mr.inputs[1].default_value = -1.2
        mr.inputs[2].default_value = 1.2
        r = nt.nodes.new("ShaderNodeValToRGB")
        e = r.color_ramp.elements
        e[0].color = (1, 0, 0, 1)
        e[1].color = (0, 0, 1, 1)
        q = e.new(0.5)
        q.color = (0, 1, 0, 1)
        L = nt.links.new
        L(g.outputs["Position"], x.inputs[0])
        L(x.outputs[0], mr.inputs[0])
        L(mr.outputs[0], r.inputs[0])
        L(r.outputs[0], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = p
else:
    glow("ambi", (0, 0, 0), 0)

s.render.bake.use_pass_color = False
s.render.bake.use_pass_direct = True
s.render.bake.use_pass_indirect = True
s.render.bake.margin = 6


def bake(o, name, size=None, samples=spp):
    t = time.time()
    s.cycles.samples = samples
    select([o])
    if size:
        im = bpy.data.images.new(name, *size, float_buffer=True)
        im.colorspace_settings.name = "Non-Color"
        for sl in o.material_slots:
            nt = sl.material.node_tree
            n = nt.nodes.new("ShaderNodeTexImage")
            n.image = im
            n.select = True
            nt.nodes.active = n
        o.data.uv_layers.active = o.data.uv_layers["UV2"]
        bpy.ops.object.bake(type="DIFFUSE", uv_layer="UV2")
        a = np.empty(size[0] * size[1] * 4, np.float32)
        im.pixels.foreach_get(a)
        np.save(LIGHT / name, a.reshape(size[1], size[0], 4)[:, :, :3])
    else:
        me = o.data
        c = me.color_attributes.new(name, "FLOAT_COLOR", "POINT")
        me.color_attributes.active_color = c
        bpy.ops.object.bake(type="DIFFUSE", target="VERTEX_COLORS")
        c = me.color_attributes[name]
        a = np.empty(len(c.data) * 4, np.float32)
        c.data.foreach_get("color", a)
        a = a.reshape(-1, 4)[:, :3]
        np.save(LIGHT / name, a)
    a = np.load(LIGHT / f"{name}.npy")
    print(
        "baked",
        name,
        round(time.time() - t),
        "s",
        "median",
        np.median(a),
        "p99",
        np.percentile(a, 99),
        "max",
        a.max(),
        flush=True,
    )


O = bpy.data.objects
if "SL" in what:
    bake(O["slats"], "SL_" + step, (2080, 256))
if "VX" in what:
    bake(O["VX"], "VX_" + step, samples=112)
    bake(O["MOUSE"], "MOUSE_" + step, samples=112)
if "LM" in what:
    bake(O["LM"], "LM_" + step, (1536, 1536), spp // 2)
