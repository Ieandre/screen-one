"""Builds the living room into build/scene.blend."""

from kit import *


def build():
    s = reset()
    random.seed(7)
    w = D.worlds.new("w")
    s.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.02, 0.03, 0.06, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.25
    M = dict(
        floor=mat(
            "floor", tex="herringbone_parquet", scale=2.2, tint=(0.66, 0.54, 0.45), rmul=0.85, bump=0.3
        ),
        wall=mat("wall", tex="plastered_wall_04", scale=2.4, tint=(0.78, 0.72, 0.66), bump=0.8),
        ceil=mat("ceil", tex="plastered_wall_04", scale=3, tint=(0.80, 0.77, 0.73), bump=0.3),
        slat=mat(
            "slat", tex="smoked_walnut_veneer", scale=1.3, tint=(0.82, 0.66, 0.54), bump=0.8, rot=math.pi / 2
        ),
        walnut=mat(
            "walnut", tex="smoked_walnut_veneer", scale=1.2, tint=(0.80, 0.62, 0.50), bump=0.6, rmul=0.85
        ),
        sofa=mat(
            "sofa", tex="poly_wool_herringbone", scale=0.62, tint=(2.5, 2.2, 1.85), bump=1.5, sheen=0.35
        ),
        cream=mat(
            "cream", tex="poly_wool_herringbone", scale=0.5, tint=(3.2, 2.9, 2.55), bump=1.2, sheen=0.4
        ),
        ochre=mat("ochre", tex="rough_linen", scale=0.4, tint=(2.2, 0.86, 0.18), bump=1.2, sheen=0.3),
        rust=mat("rust", tex="rough_linen", scale=0.4, tint=(1.55, 0.36, 0.12), bump=1.2, sheen=0.3),
        rug=mat("rug", tex="poly_wool_herringbone", scale=2.6, tint=(1.9, 1.68, 1.42), bump=2.2, sheen=0.5),
        curtain=mat("curtain", tex="rough_linen", scale=0.7, tint=(1.5, 1.30, 1.08), bump=0.8),
        leather=mat("leather", tex="fabric_leather_01", scale=0.6, tint=(0.55, 0.45, 0.40)),
        stone=mat("stone", (0.030, 0.029, 0.031), 0.16, coat=0.3),
        black=mat("black", (0.012, 0.012, 0.014), 0.32),
        rubber=mat("rubber", (0.03, 0.03, 0.034), 0.62),
        steel=mat("steel", (0.60, 0.60, 0.62), 0.30, metal=1),
        dark=mat("dark", (0.075, 0.075, 0.082), 0.36, metal=1),
        brass=mat("brass", (0.80, 0.56, 0.27), 0.26, metal=1),
        clay=mat("clay", (0.52, 0.36, 0.26), 0.8),
        chalk=mat("chalk", (0.66, 0.62, 0.56), 0.55),
        mug=mat("mug", (0.60, 0.56, 0.50), 0.25),
        pages=mat("pages", (0.72, 0.66, 0.55), 0.9),
        cap=mat("cap", (0.055, 0.055, 0.062), 0.45),
        deskmat=mat("deskmat", (0.022, 0.022, 0.026), 0.85),
        warm=mat("warm", (0, 0, 0), 1, emit=(1, 0.60, 0.27), power=16),
        under=mat("under", (0, 0, 0), 1, emit=(1, 0.60, 0.27), power=9),
        bulb=mat("bulb", (0, 0, 0), 1, emit=(1, 0.68, 0.36), power=15),
        flame=mat("flame", (0, 0, 0), 1, emit=(1, 0.5, 0.15), power=30),
        fan=mat("fan", (0, 0, 0), 1, emit=(0.55, 0.72, 1), power=5),
        tv=mat("tv", (0, 0, 0), 1, emit=(1, 1, 1), power=1),
        pcs=mat("pcs", (0, 0, 0), 1, emit=(1, 1, 1), power=1),
        macs=mat("macs", (0, 0, 0), 1, emit=(1, 1, 1), power=1),
        city=mat("city", (0, 0, 0), 1, emit=(1, 1, 1), power=1),
    )

    # ---------------------------------------------------------------- the room
    def quad(name, pts, m, uvs=None):
        me = D.meshes.new(name)
        me.from_pydata([P(*p) for p in pts], [], [tuple(range(len(pts)))])
        o = add(name, me, m, smooth=False)
        if uvs:
            for l, u in zip(o.data.uv_layers["UVMap"].data, uvs):
                l.uv = u
        return o

    quad("floor", [(-4.3, 0, 10.9), (4.3, 0, 10.9), (4.3, 0, 0), (-4.3, 0, 0)], M["floor"])
    box("ceil", 8.6, 0.18, 10.55, M["ceil"], 0, 3.01, 5.625, r=0)
    quad("ceil_top", [(-4.3, 3.12, 0), (4.3, 3.12, 0), (4.3, 3.12, 0.6), (-4.3, 3.12, 0.6)], M["ceil"])
    quad("wall_l", [(-4.3, 0, 10.9), (-4.3, 0, 0), (-4.3, 3.12, 0), (-4.3, 3.12, 10.9)], M["wall"])
    quad("wall_b", [(4.3, 0, 10.9), (-4.3, 0, 10.9), (-4.3, 3.12, 10.9), (4.3, 3.12, 10.9)], M["wall"])
    box("wall_r1", 0.12, 3.12, 1.4, M["wall"], 4.36, 1.56, 0.7, r=0)
    box("wall_r2", 0.12, 3.12, 5, M["wall"], 4.36, 1.56, 8.4, r=0)
    box("sill", 0.16, 0.07, 4.5, M["stone"], 4.36, 0.035, 3.65)
    for z in (1.42, 2.9, 4.4, 5.88):
        box("mull", 0.07, 2.9, 0.045, M["black"], 4.34, 1.5, z, r=0.006)
    for y in (0.09, 2.90):
        box("rail", 0.07, 0.045, 4.5, M["black"], 4.34, y, 3.65, r=0.006)
    for x, z, l, a in ((-4.285, 5.45, 10.9, 0), (4.285, 8.4, 5, 0)):
        box("skirt", 0.03, 0.09, l, M["black"], x, 0.045, z, r=0.004)
    # The slats: one continuous profile, unrolled for the light.
    n = 104
    pitch = 8.6 / n
    prof = []
    for i in range(n):
        x = -4.3 + i * pitch
        a = x + pitch * 0.28
        b = x + pitch * 0.72 + 0.002
        d = 0.042
        r = 0.004
        prof += (
            [(x, 0), (a, 0)]
            + [
                (a + r - r * math.cos(t), d - r + r * math.sin(t))
                for t in (0, math.pi / 6, math.pi / 3, math.pi / 2)
            ]
            + [
                (b - r + r * math.sin(t), d - r + r * math.cos(t))
                for t in (0, math.pi / 6, math.pi / 3, math.pi / 2)
            ]
            + [(b, 0)]
        )
    prof.append((4.3, 0))
    ln = [0]
    for p, q in zip(prof, prof[1:]):
        ln.append(ln[-1] + math.hypot(q[0] - p[0], q[1] - p[1]))
    ys = [0, 0.35, 0.75, 1.4, 2.1, 2.7, 3.12]
    V = [P(x, y, z) for y in ys for x, z in prof]
    k = len(prof)
    F = [
        (j * k + i, j * k + i + 1, (j + 1) * k + i + 1, (j + 1) * k + i)
        for j in range(len(ys) - 1)
        for i in range(k - 1)
    ]
    me = D.meshes.new("slats")
    me.from_pydata(V, [], F)
    o = add("slats", me, M["slat"])
    u1 = o.data.uv_layers["UVMap"]
    u2 = o.data.uv_layers.new(name="UV2")
    for p in me.polygons:
        for li in p.loop_indices:
            v = me.loops[li].vertex_index
            j, i = divmod(v, k)
            per = min(n - 1, int((prof[i][0] + 4.3) / pitch + 1e-4))
            u1.data[li].uv = (ln[i] + per * 0.37, ys[j] + per * 0.7 % 1.0)
            u2.data[li].uv = (ln[i] / ln[-1], ys[j] / 3.12)
    # Hidden lights: above the TV wall, under the console.
    box("cove", 8.4, 0.012, 0.02, M["warm"], 0, 3.08, 0.43, r=0)
    # ------------------------------------------------------------------ the TV
    box("tv_body", 2.43, 1.38, 0.022, M["black"], 0, 1.42, 0.124, r=0.006)
    box("tv_back", 1.7, 0.8, 0.05, M["black"], 0, 1.36, 0.09, r=0.02)
    # ------------------------------------------------------------- the console
    box("con_top", 3.72, 0.028, 0.46, M["stone"], 0, 0.529, 0.29, r=0.006)
    box("con_body", 3.66, 0.30, 0.40, M["walnut"], 0, 0.365, 0.27, r=0.004)
    for i in range(150):
        x = -1.80 + i * (3.6 / 149)
        if abs((x + 1.8) % 0.9) < 0.012:
            continue
        lathe("flute", [(0.0105, 0.0), (0.0105, 0.27)], M["walnut"], x, 0.23, 0.472, n=10)
    box("con_led", 3.4, 0.008, 0.02, M["under"], 0, 0.208, 0.36, r=0)
    box("bar", 1.16, 0.058, 0.10, M["rubber"], 0, 0.573, 0.36, r=0.026, seg=6)
    bring("ceramic_vase_01", -1.52, 0.543, 0.30, yaw=0.4)
    bring("ceramic_vase_04", -1.28, 0.543, 0.33, yaw=2.2, scale=(0.72, 0.72, 0.72))
    bring("wooden_bowl_01", 1.45, 0.543, 0.31, yaw=0.5)
    # -------------------------------------------------- rug and coffee table
    slab("rug", 4.5, 3.1, 0.022, 0.35, M["rug"], 0, 0.011, 3.75, bev=0.009)
    slab("table_top", 1.62, 0.88, 0.045, 0.40, M["stone"], 0, 0.4025, 3.4, bev=0.014)
    for x in (-0.46, 0.46):
        lathe(
            "table_leg",
            [(0.17, 0), (0.175, 0.01), (0.165, 0.19), (0.175, 0.36), (0.17, 0.38)],
            M["walnut"],
            x,
            0.0,
            3.4,
            n=72,
        )

    def book(x, y, z, w, h, d, m, yaw, parent=None):
        e = empty("b", x, y, z, yaw, parent)
        box("cover", w, 0.004, d, m, 0, 0.002, 0, r=0.0015, parent=e)
        box("cover", w, 0.004, d, m, 0, h - 0.002, 0, r=0.0015, parent=e)
        box("spine", 0.004, h, d, m, -w / 2 + 0.002, h / 2, 0, r=0.0015, parent=e)
        box("pages", w - 0.012, h - 0.008, d - 0.012, M["pages"], 0.001, h / 2, 0, r=0.002, parent=e)

    book(-0.50, 0.425, 3.40, 0.29, 0.034, 0.22, M["rust"], 0.22)
    book(-0.49, 0.459, 3.40, 0.25, 0.026, 0.19, M["chalk"], -0.08)
    book(-0.50, 0.485, 3.41, 0.21, 0.02, 0.16, M["leather"], 0.3)

    def mug(x, y, z, yaw, parent=None):
        e = empty("m", x, y, z, yaw, parent)
        lathe(
            "mug",
            [
                (0.026, 0),
                (0.036, 0.004),
                (0.041, 0.03),
                (0.042, 0.088),
                (0.0405, 0.09),
                (0.039, 0.088),
                (0.038, 0.03),
                (0.03, 0.008),
                (0, 0.007),
            ],
            M["mug"],
            0,
            0,
            0,
            parent=e,
        )
        pts = [
            (0.040 + 0.026 * math.sin(t), 0.047 + 0.026 * math.cos(t), 0)
            for t in [i * math.pi / 14 for i in range(15)]
        ]
        tube("handle", pts, 0.005, M["mug"], parent=e)
        lathe("coffee", [(0.0385, 0.074), (0, 0.0745)], M["leather"], 0, 0, 0, parent=e)

    mug(0.56, 0.425, 3.28, 0.6)
    lathe(
        "candle",
        [(0.0, 0), (0.045, 0.001), (0.046, 0.075), (0.044, 0.077), (0.042, 0.074), (0.041, 0.05), (0, 0.05)],
        M["chalk"],
        0.36,
        0.425,
        3.58,
    )
    lathe(
        "flame", [(0.0, 0), (0.0055, 0.008), (0.004, 0.018), (0, 0.03)], M["flame"], 0.36, 0.487, 3.58, n=16
    )
    # -------------------------------------------------------------- the sofa
    box("sofa_base", 3.0, 0.10, 0.92, M["walnut"], 0, 0.10, 5.76, r=0.01)
    for x in (-1.36, 1.36):
        for z in (5.42, 6.12):
            lathe("foot", [(0.018, 0), (0.022, 0.06)], M["black"], x, 0, z, n=20)
    cushion("sofa_deck", 3.02, 0.17, 0.98, M["sofa"], 0, 0.225, 5.77, puff=1.2, div=0.06)
    for x in (-1.0, 0, 1.0):
        cushion("seat", 1.0, 0.19, 0.86, M["sofa"], x, 0.40, 5.68, puff=3.2, div=0.036)
        cushion("back", 1.0, 0.47, 0.20, M["sofa"], x, 0.64, 6.00, tilt=-0.17, puff=3.4, div=0.036)
        cushion("rear", 1.02, 0.52, 0.15, M["sofa"], x, 0.46, 6.235, puff=1.4, div=0.045)
    for x in (-1.60, 1.60):
        cushion("arm", 0.24, 0.50, 1.10, M["sofa"], x, 0.36, 5.78, puff=1.6, div=0.045)
    for i, (x, y, z, m, t, yw, r, sz) in enumerate(
        (
            (-1.18, 0.70, 5.76, "ochre", -0.34, 0.28, 0.06, 0.46),
            (1.16, 0.71, 5.78, "rust", -0.32, -0.26, -0.05, 0.48),
            (0.80, 0.67, 5.68, "cream", -0.42, -0.10, 0.05, 0.40),
        )
    ):
        cushion(f"pillow{i}", sz, sz, 0.055, M[m], x, y, z, tilt=t, yaw=yw, roll=r, puff=7, div=0.026)
    # The throw on the back of the sofa: cloth that really falls.
    col = box("col", 3.3, 0.86, 0.50, M["black"], 0, 0.45, 6.12, r=0.07, seg=5)
    col.modifiers.new("c", "COLLISION")
    col.collision.thickness_outer = 0.012
    col.collision.cloth_friction = 25
    me = D.meshes.new("throw")
    nx, ny = 26, 56
    W, H = 0.80, 1.62
    me.from_pydata(
        [
            Vector(
                (
                    -0.62 + W * (i / nx - 0.5) + 0.05 * math.sin(j * 0.11),
                    -6.15 + H * (j / ny - 0.5) + 0.12,
                    0.95 + 0.02 * math.sin(i * 1.3),
                )
            )
            for j in range(ny + 1)
            for i in range(nx + 1)
        ],
        [],
        [
            (j * (nx + 1) + i, j * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i)
            for j in range(ny)
            for i in range(nx)
        ],
    )
    o = add("throw", me, M["cream"])
    c = o.modifiers.new("c", "CLOTH")
    c.settings.quality = 7
    c.settings.mass = 0.35
    c.settings.bending_stiffness = 0.4
    c.settings.tension_stiffness = c.settings.compression_stiffness = 18
    c.settings.air_damping = 2
    c.collision_settings.distance_min = 0.008
    c.collision_settings.use_self_collision = True
    c.point_cache.frame_end = 46
    for f in range(1, 47):
        s.frame_set(f)
    apply(o)
    s.frame_set(1)
    so = o.modifiers.new("s", "SOLIDIFY")
    so.thickness = 0.012
    so.offset = 1
    su = o.modifiers.new("u", "SUBSURF")
    su.levels = su.render_levels = 1
    apply(o)
    for p in o.data.polygons:
        p.use_smooth = True
    D.objects.remove(col)
    # ----------------------------------------- armchair, lamp, plant
    bring("mid_century_lounge_chair", 2.55, 0, 2.75, yaw=math.radians(-128), scale=(0.92, 0.92, 0.92))
    lathe("lamp_base", [(0.15, 0), (0.152, 0.006), (0.148, 0.02), (0.012, 0.024)], M["brass"], 3.5, 0, 0.95)
    lathe("lamp_stem", [(0.009, 0), (0.009, 1.47)], M["brass"], 3.5, 0.02, 0.95, n=20)
    lathe("lamp_cup", [(0.02, 0), (0.06, 0.012), (0.062, 0.03)], M["brass"], 3.5, 1.455, 0.95)
    me = D.meshes.new("bulb")
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=48, v_segments=28, radius=0.15)
    bm.to_mesh(me)
    bm.free()
    add("bulb", me, M["bulb"], P(3.5, 1.62, 0.95))
    bring("potted_plant_02", -3.80, 0, 0.62, yaw=2.2, scale=(1.32, 1.32, 1.32))

    # ---------------------------------------------------------- the curtains
    def drape(z, w, sgn):
        nx = 150
        ny = 22
        amp = lambda t, y: (0.045 + 0.02 * math.sin(t * 3 + 1)) * (0.75 + 0.35 * (1 - y))
        V = []
        for j in range(ny + 1):
            y = j / ny
            for i in range(nx + 1):
                t = i / nx * w * 46 + 0.5 * math.sin(i / nx * 7 + sgn) + 0.35 * math.sin(y * 2.2 + i * 0.05)
                V.append(
                    P(
                        4.16 + amp(i / nx * 6, y) * math.sin(t),
                        0.03 + y * 2.87,
                        z + (i / nx - 0.5) * w * (1 - 0.06 * math.sin(y * 3)) + 0.012 * math.cos(t * 2),
                    )
                )
        me = D.meshes.new("drape")
        me.from_pydata(
            V,
            [],
            [
                (j * (nx + 1) + i, j * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i)
                for j in range(ny)
                for i in range(nx)
            ],
        )
        o = add("drape", me, M["curtain"])
        so = o.modifiers.new("s", "SOLIDIFY")
        so.thickness = 0.004
        apply(o)

    drape(1.22, 0.86, 1)
    drape(6.12, 0.86, 2)
    tube("rod", [(4.16, 2.905, 0.7), (4.16, 2.905, 6.7)], 0.011, M["brass"])
    # ---------------------------------------------------- the desk and the PC
    pc = empty("pc", -3.82, 0, 3.2, math.pi / 2)
    slab("desk", 1.74, 0.74, 0.036, 0.05, M["walnut"], 0, 0.742, 0, bev=0.006, parent=pc)
    for x in (-0.78, 0.78):
        tube("leg", [(x, 0.0, -0.30), (x, 0.72, -0.30)], 0.014, M["black"], parent=pc)
        tube("leg", [(x, 0.0, 0.30), (x, 0.72, 0.30)], 0.014, M["black"], parent=pc)
        tube("leg", [(x, 0.03, -0.30), (x, 0.03, 0.30)], 0.011, M["black"], parent=pc)
    slab("deskmat", 0.92, 0.36, 0.003, 0.02, M["deskmat"], -0.02, 0.7615, 0.17, bev=0.001, parent=pc)
    box("mon", 0.775, 0.446, 0.016, M["black"], 0, 1.17, -0.113, r=0.006, parent=pc)
    box("mon_back", 0.42, 0.26, 0.03, M["dark"], 0, 1.15, -0.135, r=0.013, parent=pc)
    tube("mon_arm", [(0, 1.12, -0.15), (0, 0.78, -0.17)], 0.018, M["dark"], parent=pc)
    slab("mon_foot", 0.27, 0.19, 0.01, 0.05, M["dark"], 0, 0.766, -0.15, bev=0.003, parent=pc)
    # Key by key; the KEY map ties each one to its light on the site.
    slab("kb", 0.445, 0.176, 0.013, 0.014, M["dark"], -0.06, 0.770, 0.19, bev=0.004, parent=pc)
    bm = bmesh.new()
    lay = bm.loops.layers.uv.new("UVMap")
    kl = bm.loops.layers.uv.new("KEY")
    for i in range(70):
        y, x = divmod(i, 14)
        b = bmesh.new()
        bmesh.ops.create_cube(b, size=1)
        for v in b.verts:
            s2 = 1 if v.co.z < 0 else 0.84
            v.co = Vector((v.co.x * 0.0262 * s2, v.co.y * 0.0268 * s2, v.co.z * 0.009))
        bmesh.ops.bevel(b, geom=b.edges[:], offset=0.0022, segments=3, profile=0.6, affect="EDGES")
        m2 = D.meshes.new("t")
        b.to_mesh(m2)
        b.free()
        m2.transform(Matrix.Translation(P((x - 6.5) * 0.0292, 0, (y - 2) * 0.0302)))
        n0 = len(bm.faces)
        bm.from_mesh(m2)
        bm.faces.ensure_lookup_table()
        for f in bm.faces[n0:]:
            for l in f.loops:
                l[kl].uv = ((i + 0.5) / 70, 0.5)
                l[lay].uv = (l.vert.co.x * 8, l.vert.co.y * 8)
    me = D.meshes.new("caps")
    bm.to_mesh(me)
    bm.free()
    add("caps", me, M["cap"], P(-0.06, 0.7815, 0.19), uv=False, parent=pc)
    me = D.meshes.new("mouse")
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=40, v_segments=24, radius=1)
    for v in bm.verts:
        q = v.co
        q.z = max(q.z, -0.25)
        f = lambda a, e: math.copysign(abs(a) ** e, a)
        v.co = Vector(
            (
                f(q.x, 0.82) * 0.032 * (1 - 0.10 * q.y),
                f(q.y, 0.85) * 0.056,
                (q.z + 0.25) * 0.027 * (1 - 0.18 * q.y - 0.1 * q.y * q.y),
            )
        )
    bm.to_mesh(me)
    bm.free()
    add("mouse", me, M["rubber"], P(0.30, 0.763, 0.2), parent=pc)
    t = empty("tower", 0.64, 0.76, -0.06, 0, pc)
    for a in (
        (0.215, 0.012, 0.42, 0, 0.448, 0),
        (0.215, 0.012, 0.42, 0, 0.012, 0),
        (0.012, 0.44, 0.42, 0.1015, 0.23, 0),
        (0.20, 0.44, 0.012, 0, 0.23, -0.204),
        (0.205, 0.44, 0.014, 0, 0.23, 0.203),
    ):
        box("case", *a[:3], M["black"], *a[3:], r=0.004, parent=t)
    for y in (0.10, 0.23, 0.36):
        pts = [
            (0.055 * math.cos(q), y + 0.055 * math.sin(q), 0.2115)
            for q in [i * 2 * math.pi / 40 for i in range(41)]
        ]
        tube("ring", pts, 0.0026, M["fan"], n=8, parent=t)
        lathe(
            "hub", [(0.02, 0), (0.018, 0.006), (0, 0.007)], M["dark"], 0, 0, 0, n=24, parent=t
        ).matrix_basis = Matrix.Translation(P(0, y, 0.208)) @ Matrix.Rotation(math.pi / 2, 4, "X")
        for b in range(7):
            q = b * 2 * math.pi / 7
            o = box(
                "blade",
                0.012,
                0.036,
                0.002,
                M["dark"],
                0.034 * math.cos(q),
                y + 0.034 * math.sin(q),
                0.2105,
                r=0.0008,
                seg=1,
                parent=t,
            )
            o.rotation_euler = (0.5, -q + math.pi / 2, 0)
    mug(-0.66, 0.76, 0.12, 2.4, pc)
    q = bring("ceramic_vase_03", 0, 0, 0, scale=(0.7, 0.7, 0.7))
    for o in q:
        o.parent = pc
        o.location = P(-0.72, 0.76, -0.20)
    # The shelf and the frames, above the desk.
    box("shelf", 0.24, 0.032, 2.3, M["walnut"], -4.17, 1.92, 3.2, r=0.004)
    z = 2.15
    cols = ["rust", "chalk", "leather", "ochre", "deskmat", "clay", "cream", "chalk", "walnut"]
    while z < 4.25:
        if 2.95 < z < 3.35:
            z = 3.36
        th = random.uniform(0.018, 0.045)
        h = random.uniform(0.19, 0.29)
        d = random.uniform(0.14, 0.19)
        m = M[random.choice(cols)]
        e = empty("v", -4.17, 1.936, z + th / 2)
        lean = 0
        box("vb", d, h, th, m, 0, h / 2, 0, r=0.002, seg=2, parent=e)
        box("vp", d - 0.01, h - 0.012, th - 0.006, M["pages"], 0.006, h / 2 + 0.004, 0, r=0, parent=e)
        z += th + 0.0015
        if random.random() < 0.06:
            z += 0.10
    q = bring("ceramic_vase_04", -4.17, 1.936, 3.14, yaw=1.1, scale=(0.8, 0.8, 0.8))
    bring("hanging_picture_frame_01", -4.29, 1.62, 1.75, yaw=math.pi / 2, scale=(1.05, 1.05, 1.05))
    bring("hanging_picture_frame_01", -4.29, 1.62, 4.98, yaw=math.pi / 2, scale=(1.05, 1.05, 1.05))
    for o in [o for o in D.objects if o.name.startswith("hanging_picture")]:
        bm = bmesh.new()
        bm.from_mesh(o.data)
        g = [i for i, m in enumerate(o.data.materials) if "glass" in m.name]
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index in g], context="FACES")
        bm.to_mesh(o.data)
        bm.free()
    # ------------------------------------------------- the Mac, by the window
    mc = empty("mac", 3.88, 0, 3.4, -math.pi / 2)
    slab("sidedesk", 1.94, 0.54, 0.036, 0.05, M["walnut"], 0, 0.7845, 0, bev=0.006, parent=mc)
    for x in (-0.86, 0.86):
        for zz in (-0.19, 0.19):
            tube("leg", [(x, 0, zz), (x, 0.768, zz)], 0.013, M["brass"], parent=mc)
    slab("mac_base", 0.50, 0.345, 0.013, 0.022, M["steel"], 0, 0.8115, 0.0825, bev=0.004, parent=mc)
    slab("mac_well", 0.43, 0.135, 0.001, 0.006, M["black"], 0, 0.8182, 0.0, bev=0, parent=mc)
    slab("mac_pad", 0.19, 0.115, 0.0008, 0.010, M["dark"], 0, 0.8182, 0.165, bev=0, parent=mc)
    for y in range(5):
        for x in range(14):
            box(
                "mk",
                0.0262,
                0.0022,
                0.0222,
                M["cap"],
                (x - 6.5) * 0.0300,
                0.8198,
                (y - 2) * 0.0258,
                r=0.0008,
                seg=1,
                parent=mc,
            )
    lid = empty("lid", 0, 0.818, -0.09, 0, mc, pitch=0.24)
    lid.rotation_euler = (-0.24, 0, 0)
    o = slab("lid_shell", 0.50, 0.326, 0.007, 0.018, M["steel"], 0, 0, 0, bev=0.0025, parent=lid)
    o.location = P(0, 0.163, -0.004)
    o.rotation_euler = (math.pi / 2, 0, 0)
    o = slab("lid_glass", 0.486, 0.312, 0.001, 0.012, M["black"], 0, 0, 0, bev=0, parent=lid)
    o.location = P(0, 0.164, 0.0002)
    o.rotation_euler = (math.pi / 2, 0, 0)
    mug(0.60, 0.8025, 0.02, -0.5, mc)
    q = bring("ceramic_vase_01", 0, 0, 0, scale=(0.75, 0.75, 0.75))
    for o in q:
        o.parent = mc
        o.location = P(-0.72, 0.8025, -0.02)
    # The ceiling spots.
    spot("sp1", (0, 2.9, 3.4), (0, 0.4, 3.4), 26, (1, 0.74, 0.48), angle=52)
    spot("sp2", (-3.55, 2.9, 1.2), (-3.80, 0.6, 0.62), 14, (1, 0.76, 0.5), angle=44)
    spot("sp3", (-3.3, 2.9, 3.2), (-3.95, 0.8, 3.2), 12, (1, 0.80, 0.60), angle=62)
    spot("sp4", (2.55, 2.9, 3.0), (2.55, 0.4, 2.75), 12, (1, 0.74, 0.48), angle=46)

    # The screens and the city.
    def screen(name, w, h, m, x, y, z, parent=None):
        me = D.meshes.new(name)
        me.from_pydata(
            [P(-w / 2, -h / 2, 0), P(w / 2, -h / 2, 0), P(w / 2, h / 2, 0), P(-w / 2, h / 2, 0)],
            [],
            [(0, 1, 2, 3)],
        )
        o = add(name, me, m, P(x, y, z), parent=parent, uv=False, smooth=False)
        u = me.uv_layers.new(name="UVMap")
        for l, c in zip(u.data, ((0, 0), (1, 0), (1, 1), (0, 1))):
            l.uv = c
        return o

    screen("screen_tv", 2.4, 1.35, M["tv"], 0, 1.42, 0.1365)
    screen("screen_pc", 0.75, 0.422, M["pcs"], 0, 1.17, -0.1035, pc)
    screen("screen_mac", 0.476, 0.298, M["macs"], 0, 0.165, 0.0012, lid)
    n = 48
    R = 14
    h0, h1 = -R * math.tan(math.radians(26)), R * math.tan(math.radians(26))
    V = []
    U = []
    for i in range(n + 1):
        a = math.radians(-90 + 180 * i / n)
        for y in (h0, h1):
            V.append(P(4.4 + R * math.cos(a), 1.5 + y, 3.65 + R * math.sin(a)))
    me = D.meshes.new("city")
    me.from_pydata(V, [], [(2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1) for i in range(n)])
    o = add("city", me, M["city"], uv=False)
    u = me.uv_layers.new(name="UVMap")
    for p in me.polygons:
        for li in p.loop_indices:
            v = me.loops[li].vertex_index
            u.data[li].uv = (v // 2 / n, v % 2)
    return s, M


def light(s):
    o = D.objects["cove"]
    o.location = P(0, 3.035, 0.335)
    o.scale = (1, 0.35, 3.4)
    glow("warm", (1, 0.58, 0.27), 34)
    glow("under", (1, 0.60, 0.30), 20)
    glow("bulb", (1, 0.70, 0.40), 20)
    for n, w in (("sp1", 150), ("sp2", 110), ("sp3", 90), ("sp4", 80)):
        D.objects[n].data.energy = w
    # The open kitchen behind the sofa, and the city through the window.
    area("fill", (0, 2.75, 9.9), (0, 0.6, 5.4), 4, 1, 95, (1, 0.84, 0.70))
    area("night", (4.22, 1.5, 3.65), (0, 1.2, 3.9), 4.4, 2.7, 64, (0.42, 0.58, 1))
    # The light behind the TV: on the site, it takes the colors of the screen.
    k = mat("ambi", (0, 0, 0), 1, emit=(1, 1, 1), power=1)
    for n, w, h, x, y in (
        ("amb_l", 0.02, 1.1, -1.12, 1.42),
        ("amb_r", 0.02, 1.1, 1.12, 1.42),
        ("amb_t", 2.1, 0.02, 0, 2.02),
        ("amb_b", 2.1, 0.02, 0, 0.82),
    ):
        box(n, w, h, 0.004, k, x, y, 0.108, r=0)


if __name__ == "__main__":
    s, M = build()
    light(s)
    C.view_layer.update()
    show(M["pcs"], README_SCREENS / "search.webp", 2.2)
    show(M["macs"], README_SCREENS / "series.webp", 2.2)
    show(M["city"], WORK / "city.jpg", 1.2)
    bpy.ops.wm.save_as_mainfile(filepath=str(WORK / "scene.blend"))
    print(
        "scene:",
        len(D.objects),
        "objects,",
        sum(len(o.data.polygons) for o in D.objects if o.type == "MESH"),
        "faces",
    )
