"""The tools the living room is modelled with. Every position is in the site's
axes (x right, y up, z towards the viewer), in meters; P() turns it into
Blender's."""

import math, random
from pathlib import Path
import bpy  # First: it brings bmesh and mathutils.
import bmesh
from mathutils import Euler, Matrix, Vector

HERE = Path(__file__).resolve().parent
WORK = HERE / "build"
MODELS = WORK / "models"
TEXTURES = WORK / "textures"
LIGHT = WORK / "light"
README_SCREENS = HERE.parents[1] / "docs" / "readme" / "screenshots"
SITE_ASSETS = HERE.parents[1] / "site" / "src" / "scene" / "assets"
random.seed(7)
C = bpy.context
D = bpy.data


def P(x, y, z):
    return Vector((x, -z, y))


def use_gpu(s):
    p = C.preferences.addons["cycles"].preferences
    for kind in ("METAL", "OPTIX", "CUDA", "HIP"):
        try:
            p.compute_device_type = kind
        except TypeError:
            continue
        p.get_devices()
        found = [d for d in p.devices if d.type == kind]
        if found:
            for d in p.devices:
                d.use = d.type == kind
            s.cycles.device = "GPU"
            return


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = C.scene
    s.render.engine = "CYCLES"
    use_gpu(s)
    s.view_settings.view_transform = "AgX"
    s.view_settings.look = "AgX - Medium High Contrast"
    return s


def img(path, data=False):
    i = D.images.load(str(path), check_existing=True)
    if data:
        i.colorspace_settings.name = "Non-Color"
    return i


def mat(
    name,
    color=(0.8, 0.8, 0.8),
    rough=0.5,
    metal=0,
    tex=None,
    scale=1,
    tint=None,
    bump=1,
    emit=None,
    power=0,
    sheen=0,
    coat=0,
    rmul=None,
    rot=0,
):
    m = D.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]
    L = nt.links.new
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    b.inputs["Sheen Weight"].default_value = sheen
    b.inputs["Coat Weight"].default_value = coat
    m["tex"] = tex or ""
    m["scale"] = scale
    m["tint"] = list(tint or (1, 1, 1))
    m["bump"] = bump
    m["rmul"] = rmul or 1.0
    m["rot"] = rot
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = power
    if tex:
        uv = nt.nodes.new("ShaderNodeUVMap")
        uv.uv_map = "UVMap"
        mp = nt.nodes.new("ShaderNodeMapping")
        mp.inputs["Scale"].default_value = (1 / scale,) * 3
        mp.inputs["Rotation"].default_value[2] = rot
        L(uv.outputs[0], mp.inputs[0])

        def t(k, data):
            n = nt.nodes.new("ShaderNodeTexImage")
            n.image = img(TEXTURES / f"{tex}_{k}.jpg", data)
            L(mp.outputs[0], n.inputs[0])
            return n

        d = t("diff", False)
        mx = nt.nodes.new("ShaderNodeMix")
        mx.data_type = "RGBA"
        mx.blend_type = "MULTIPLY"
        mx.inputs[0].default_value = 1
        L(d.outputs[0], mx.inputs[6])
        mx.inputs[7].default_value = (*(tint or (1, 1, 1)), 1)
        L(mx.outputs[2], b.inputs["Base Color"])
        r = t("rough", True)
        mu = nt.nodes.new("ShaderNodeMath")
        mu.operation = "MULTIPLY"
        mu.use_clamp = True
        mu.inputs[1].default_value = rmul or 1
        L(r.outputs[0], mu.inputs[0])
        L(mu.outputs[0], b.inputs["Roughness"])
        n = t("nor", True)
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nm.uv_map = "UVMap"
        nm.inputs["Strength"].default_value = bump
        L(n.outputs[0], nm.inputs["Color"])
        L(nm.outputs[0], b.inputs["Normal"])
    return m


def boxuv(o):
    me = o.data
    uv = me.uv_layers.get("UVMap") or me.uv_layers.new(name="UVMap")
    mw = o.matrix_basis.to_scale()
    off = (random.random() * 3, random.random() * 3)
    for p in me.polygons:
        n = p.normal
        a = max(range(3), key=lambda i: abs(n[i]))
        u, v = [(1, 2), (0, 2), (0, 1)][a]
        for li in p.loop_indices:
            c = me.vertices[me.loops[li].vertex_index].co
            uv.data[li].uv = (c[u] * mw[u] + off[0], c[v] * mw[v] + off[1])


def add(name, me, m, loc=(0, 0, 0), rot=(0, 0, 0), uv=True, parent=None, smooth=True):
    o = D.objects.new(name, me)
    C.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = rot
    for x in m if isinstance(m, (list, tuple)) else [m]:
        me.materials.append(x)
    for p in me.polygons:
        p.use_smooth = smooth
    if smooth:
        me.set_sharp_from_angle(angle=math.radians(42))
    if parent:
        o.parent = parent
    if uv:
        boxuv(o)
    return o


def apply(o):
    dg = C.evaluated_depsgraph_get()
    me = D.meshes.new_from_object(o.evaluated_get(dg))
    o.modifiers.clear()
    o.data = me
    return o


def box(name, w, h, d, m, x, y, z, r=0.004, seg=3, rot=0, parent=None, uv=True):
    """A box with softened edges."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=(w, d, h), verts=bm.verts)
    if r:
        bmesh.ops.bevel(
            bm,
            geom=bm.edges[:],
            offset=min(r, w * 0.49, h * 0.49, d * 0.49),
            segments=seg,
            profile=0.5,
            affect="EDGES",
        )
    me = D.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = add(name, me, m, P(x, y, z), (0, 0, rot), uv, parent, smooth=bool(r))
    if r:
        flat(o)
    return o


def flat(o, ang=40):
    """Smooth, but real edges stay sharp, with weighted normals."""
    w = o.modifiers.new("wn", "WEIGHTED_NORMAL")
    w.keep_sharp = True
    apply(o)


def lathe(name, prof, m, x, y, z, n=64, parent=None):
    bm = bmesh.new()
    rings = [
        [
            bm.verts.new((r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), h))
            for i in range(n)
        ]
        for r, h in prof
    ]
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    if prof[0][0] > 1e-4:
        bm.faces.new(rings[0][::-1])
    if prof[-1][0] > 1e-4:
        bm.faces.new(rings[-1])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = D.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    return add(name, me, m, P(x, y, z), parent=parent)


def tube(name, pts, r, m, n=16, parent=None):
    cu = D.curves.new(name, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = r
    cu.bevel_resolution = n // 4
    cu.use_fill_caps = True
    sp = cu.splines.new("POLY")
    sp.points.add(len(pts) - 1)
    for q, p in zip(sp.points, pts):
        q.co = (*P(*p), 1)
    o = D.objects.new(name, cu)
    C.collection.objects.link(o)
    dg = C.evaluated_depsgraph_get()
    me = D.meshes.new_from_object(o.evaluated_get(dg))
    D.objects.remove(o)
    return add(name, me, m, parent=parent)


def slab(name, w, d, h, rad, m, x, y, z, bev=0.008, rot=0, parent=None, power=2.6):
    """A top with superellipse corners."""
    pts = []
    for cx, cz, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
        for i in range(13):
            a = math.radians(a0 + i * 7.5)
            c, s = math.cos(a), math.sin(a)
            e = 2 / power
            pts.append(
                (
                    cx * (w / 2 - rad) + math.copysign(abs(c) ** e, c) * rad,
                    cz * (d / 2 - rad) + math.copysign(abs(s) ** e, s) * rad,
                )
            )
    bm = bmesh.new()
    v = [bm.verts.new((a, b, -h / 2)) for a, b in pts]
    bmesh.ops.remove_doubles(bm, verts=v, dist=1e-5)
    f = bm.faces.new([x for x in bm.verts])
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    bmesh.ops.translate(bm, vec=(0, 0, h), verts=[q for q in r["geom"] if isinstance(q, bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bev:
        bmesh.ops.bevel(
            bm,
            geom=[e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6],
            offset=bev,
            segments=4,
            profile=0.5,
            affect="EDGES",
        )
    me = D.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = add(name, me, m, P(x, y, z), (0, 0, rot), parent=parent)
    flat(o)
    return o


def cushion(name, w, h, d, m, x, y, z, tilt=0, yaw=0, puff=4, frames=24, roll=0, div=0.028, flatness=1):
    """A real cushion: a cover blown up by a cloth simulation."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=(w, d, h), verts=bm.verts)
    for ax, L in ((0, w), (1, d), (2, h)):
        n = max(2, round(L / div))
        for i in range(1, n):
            c = [0, 0, 0]
            c[ax] = -L / 2 + L * i / n
            no = [0, 0, 0]
            no[ax] = 1
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=c, plane_no=no)
    for v in bm.verts:
        v.co += Vector([random.gauss(0, 0.0012) for _ in range(3)])
    me = D.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = add(name, me, m)
    c = o.modifiers.new("c", "CLOTH")
    q = c.settings
    q.quality = 6
    q.mass = 0.25
    q.tension_stiffness = q.compression_stiffness = 22
    q.shear_stiffness = 9
    q.bending_stiffness = 0.25
    q.air_damping = 4
    q.use_pressure = True
    q.uniform_pressure_force = puff
    q.shrink_min = -0.035
    q.effector_weights.gravity = 0
    c.point_cache.frame_start = 1
    c.point_cache.frame_end = frames
    for f in range(1, frames + 1):
        C.scene.frame_set(f)
    apply(o)
    C.scene.frame_set(1)
    su = o.modifiers.new("s", "SUBSURF")
    su.levels = su.render_levels = 1
    apply(o)
    for p in o.data.polygons:
        p.use_smooth = True
    zs = [v.co.z for v in o.data.vertices]
    o.location = P(x, y, z)
    o.rotation_euler = Euler((tilt, roll, yaw))
    boxuv(o)
    return o


def bring(k, x, y, z, yaw=0, scale=(1, 1, 1), keep=None):
    b = set(D.objects)
    bpy.ops.import_scene.gltf(filepath=str(MODELS / k / "model.gltf"))
    n = [o for o in D.objects if o not in b]
    C.view_layer.update()
    W = Matrix.Translation(P(x, y, z)) @ Matrix.Rotation(yaw, 4, "Z") @ Matrix.Diagonal((*scale, 1))
    out = []
    for o in n:
        if o.type != "MESH" or (keep and not keep(o.name)):
            continue
        o.data = o.data.copy()
        o.data.transform(W @ o.matrix_world)
        out.append(o)
    for o in out:
        o.parent = None
        o.matrix_world = Matrix()
        o.data.uv_layers[0].name = "UVMap"
    for o in n:
        if o not in out:
            D.objects.remove(o)
    return out


def empty(name, x, y, z, yaw=0, parent=None, pitch=0):
    o = D.objects.new(name, None)
    C.collection.objects.link(o)
    o.location = P(x, y, z)
    o.rotation_euler = Euler((pitch, 0, yaw))
    o.parent = parent
    return o


def area(name, p, t, w, h, watt, color):
    l = D.lights.new(name, "AREA")
    l.shape = "RECTANGLE"
    l.size = w
    l.size_y = h
    l.energy = watt
    l.color = color
    o = D.objects.new(name, l)
    C.collection.objects.link(o)
    a = P(*p)
    o.location = a
    o.rotation_euler = (P(*t) - a).to_track_quat("-Z", "Y").to_euler()
    o.visible_camera = False
    o.visible_glossy = False
    return o


def glow(name, color, power):
    b = D.materials[name].node_tree.nodes["Principled BSDF"]
    b.inputs["Emission Color"].default_value = (*color, 1)
    b.inputs["Emission Strength"].default_value = power


def show(m, path, power):
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]
    uv = nt.nodes.new("ShaderNodeUVMap")
    uv.uv_map = "UVMap"
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = img(path)
    nt.links.new(uv.outputs[0], t.inputs[0])
    nt.links.new(t.outputs[0], b.inputs["Emission Color"])
    b.inputs["Emission Strength"].default_value = power


def spot(name, p, t, watt, color, size=0.05, angle=60, blend=0.8):
    l = D.lights.new(name, "SPOT")
    l.energy = watt
    l.color = color
    l.shadow_soft_size = size
    l.spot_size = math.radians(angle)
    l.spot_blend = blend
    o = D.objects.new(name, l)
    C.collection.objects.link(o)
    a = P(*p)
    o.location = a
    o.rotation_euler = (P(*t) - a).to_track_quat("-Z", "Y").to_euler()
    return o


def camera(p, t, fov_v, w, h, fstop=None, focus=None):
    c = D.cameras.new("cam")
    o = D.objects.new("cam", c)
    C.collection.objects.link(o)
    a = P(*p)
    b = P(*t)
    o.location = a
    o.rotation_euler = (b - a).to_track_quat("-Z", "Y").to_euler()
    c.sensor_fit = "VERTICAL"
    c.angle = math.radians(fov_v)
    C.scene.camera = o
    C.scene.render.resolution_x = w
    C.scene.render.resolution_y = h
    if fstop:
        c.dof.use_dof = True
        c.dof.aperture_fstop = fstop
        c.dof.focus_distance = focus or (b - a).length
    return o


def shoot(path, spp=64):
    s = C.scene
    s.cycles.samples = spp
    s.cycles.use_denoising = True
    s.cycles.use_adaptive_sampling = True
    s.cycles.max_bounces = 8
    s.render.image_settings.file_format = "JPEG"
    s.render.image_settings.quality = 90
    s.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)
