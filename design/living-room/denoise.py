"""Open Image Denoise on a picture of light, through Blender's compositor."""

import bpy
import numpy as np


def denoise(a, tmp):
    h, w = a.shape[:2]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    im = bpy.data.images.new("src", w, h, float_buffer=True)
    im.colorspace_settings.name = "Non-Color"
    b = np.ones((h, w, 4), np.float32)
    b[:, :, :3] = a
    im.pixels.foreach_set(b.ravel())
    im.filepath_raw = tmp + "_in.exr"
    im.file_format = "OPEN_EXR"
    im.save()
    im = bpy.data.images.load(tmp + "_in.exr")
    im.colorspace_settings.name = "Non-Color"
    t = bpy.data.node_groups.new("c", "CompositorNodeTree")
    s.compositing_node_group = t
    t.interface.new_socket(name="Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    i = t.nodes.new("CompositorNodeImage")
    i.image = im
    d = t.nodes.new("CompositorNodeDenoise")
    o = t.nodes.new("NodeGroupOutput")
    t.links.new(i.outputs[0], d.inputs[0])
    t.links.new(d.outputs[0], o.inputs[0])
    if "HDR" in d.inputs:
        d.inputs["HDR"].default_value = True
    c = bpy.data.cameras.new("c")
    co = bpy.data.objects.new("c", c)
    s.collection.objects.link(co)
    s.camera = co
    s.render.engine = "BLENDER_WORKBENCH"
    s.render.resolution_x = w
    s.render.resolution_y = h
    s.render.resolution_percentage = 100
    s.view_settings.view_transform = "Raw"
    s.render.image_settings.file_format = "OPEN_EXR"
    s.render.image_settings.color_depth = "32"
    s.render.filepath = tmp + "_out.exr"
    bpy.ops.render.render(write_still=True)
    r = bpy.data.images.load(tmp + "_out.exr")
    r.colorspace_settings.name = "Non-Color"
    q = np.empty(w * h * 4, np.float32)
    r.pixels.foreach_get(q)
    return q.reshape(h, w, 4)[:, :, :3]
