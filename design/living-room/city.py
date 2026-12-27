"""The city at night, all around the window: build/city.jpg."""

from kit import *

WORK.mkdir(exist_ok=True)
s = reset()
random.seed(11)
w = D.worlds.new("w")
s.world = w
w.use_nodes = True
nt = w.node_tree
bg = nt.nodes["Background"]
tc = nt.nodes.new("ShaderNodeTexCoord")
sx = nt.nodes.new("ShaderNodeSeparateXYZ")
r = nt.nodes.new("ShaderNodeValToRGB")
nt.links.new(tc.outputs["Generated"], sx.inputs[0])
nt.links.new(sx.outputs[2], r.inputs[0])
nt.links.new(r.outputs[0], bg.inputs[0])
e = r.color_ramp.elements
e[0].position = 0
e[0].color = (0.30, 0.16, 0.12, 1)
e[1].position = 0.55
e[1].color = (0.006, 0.012, 0.035, 1)
q = e.new(0.12)
q.color = (0.07, 0.075, 0.13, 1)
bg.inputs[1].default_value = 0.55


def tower(m, warm):
    nt = m.node_tree
    L = nt.links.new
    b = nt.nodes["Principled BSDF"]
    uv = nt.nodes.new("ShaderNodeUVMap")
    uv.uv_map = "UVMap"
    br = nt.nodes.new("ShaderNodeTexBrick")
    br.offset = 0
    br.inputs["Scale"].default_value = 1
    br.inputs["Brick Width"].default_value = 1.7
    br.inputs["Row Height"].default_value = 2.7
    br.inputs["Mortar Size"].default_value = 0.5
    br.inputs["Mortar Smooth"].default_value = 0.05
    br.inputs["Color1"].default_value = (0, 0, 0, 1)
    br.inputs["Color2"].default_value = (1, 1, 1, 1)
    br.inputs["Mortar"].default_value = (0, 0, 0, 1)
    L(uv.outputs[0], br.inputs[0])
    ra = nt.nodes.new("ShaderNodeValToRGB")
    L(br.outputs[0], ra.inputs[0])
    e = ra.color_ramp.elements
    e[0].position = 0.80
    e[0].color = (0.004, 0.006, 0.011, 1)
    e[1].position = 0.98
    e[1].color = (1, 0.62, 0.27, 1) if warm else (0.72, 0.86, 1, 1)
    k = e.new(0.87)
    k.color = (0.5, 0.24, 0.08, 1) if warm else (0.16, 0.24, 0.36, 1)
    L(ra.outputs[0], b.inputs["Emission Color"])
    b.inputs["Emission Strength"].default_value = 2.6


M = [mat(f"t{i}", (0.018, 0.02, 0.026), 0.35) for i in range(4)]
for i, m in enumerate(M):
    tower(m, i != 3)
for i in range(900):
    d = random.uniform(150, 1500)
    a = random.uniform(-90, 90)
    x = d * math.sin(math.radians(a))
    dz = d * math.cos(math.radians(a)) + 6
    h = max(14, random.gauss(46, 24) + (random.random() < 0.13) * random.uniform(50, 150))
    W = random.uniform(16, 38)
    box(
        f"b{i}",
        W,
        h,
        random.uniform(16, 38),
        random.choice(M),
        x,
        h / 2 - 62,
        -dz,
        r=0,
        rot=random.choice([0, 0, 0.35, -0.4]),
    )
for i in range(60):
    d = random.uniform(120, 900)
    x = d * math.tan(math.radians(random.uniform(-60, 60)))
    box(
        f"s{i}",
        random.uniform(3, 9),
        random.uniform(1, 3),
        0.5,
        mat(
            f"n{i}",
            emit=random.choice([(1, 0.18, 0.12), (0.2, 0.6, 1), (1, 0.45, 0.1), (1, 0.2, 0.6)]),
            power=6,
        ),
        x,
        random.uniform(-50, 10),
        -d,
        r=0,
    )
box("g", 4000, 1, 2400, mat("g", (0.02, 0.02, 0.022), 0.6), 0, -62.5, -1200, r=0)
for i in range(26):
    a = random.uniform(-900, 900)
    box(
        f"r{i}",
        6,
        0.4,
        1500,
        mat(f"rm{i}", emit=(1, 0.42, 0.12), power=1.6),
        a,
        -61.8,
        -900,
        r=0,
        rot=random.uniform(-0.25, 0.25),
    )
# The haze of distance.
for m in M + [D.materials["g"]]:
    nt = m.node_tree
    out = nt.nodes["Material Output"]
    b = nt.nodes["Principled BSDF"]
    mx = nt.nodes.new("ShaderNodeMixShader")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[0].default_value = (0.075, 0.085, 0.14, 1)
    em.inputs[1].default_value = 0.75
    cd = nt.nodes.new("ShaderNodeCameraData")
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.inputs[1].default_value = 150
    mr.inputs[2].default_value = 1700
    mr.inputs[4].default_value = 0.86
    nt.links.new(cd.outputs["View Distance"], mr.inputs[0])
    nt.links.new(mr.outputs[0], mx.inputs[0])
    nt.links.new(b.outputs[0], mx.inputs[1])
    nt.links.new(em.outputs[0], mx.inputs[2])
    nt.links.new(mx.outputs[0], out.inputs[0])
c = camera((0, 0, 0), (0, 0, -100), 46, 2816, 832)
c.data.type = "PANO"
c.data.panorama_type = "EQUIRECTANGULAR"
c.data.longitude_min = math.radians(-88)
c.data.longitude_max = math.radians(88)
c.data.latitude_min = math.radians(-26)
c.data.latitude_max = math.radians(26)
s.cycles.max_bounces = 2
shoot(WORK / "city.jpg", 32)
