"""Makes the signs (Blender's own Python module, `pip install bpy`, and shapely):

    PYTHONPATH=<bpy>:<shapely> python3 tool/paths/signs/render.py <out-dir> [name ...]

Each sign is a small scene of signs.py, and each picture of a told step one of
steps.py, made in its own way, and all of them
are lit from above as the app's own A is: that light is what makes them one
family. What comes out has no colour, only light: `<name>.png`, which make.py
turns into what the app reads, and the app gives it its path's colour
(lib/paths/sign.dart).

SM and SIZE in the environment: samples and pixels (72, 1000).
"""
import math
import os
import random
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import bpy  # noqa: E402
from mathutils import Euler, Vector  # noqa: E402

import shapes as sh  # noqa: E402

SM, SIZE = int(os.environ.get("SM", 72)), int(os.environ.get("SIZE", 1000))
K = .045  # a shape's hundred points are 4.5 of Blender's


class Stage:
    """An empty stage: a camera in front, the lights above, and the pieces a
    sign is made of. Everything is said in the shapes' own points: x to the
    right, y up, z towards the one who looks."""

    def __init__(self):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.sc = bpy.context.scene
        self.light = self.matter(.62, .34, .25)
        self.dark = self.matter(.05, .3, .6)
        self.mid = self.matter(.22, .34, .4)
        self.glow = self.matter(.95, .5, 0, .55)
        self.pearl = self.matter(.92, .2, .6, .1)
        self.root = self.empty()
        self.key = (-1.2, 6.4, 2.9)
        self.rim = 1.0
        self.fill = 1.0
        self.turn = (-8, -30, -11)
        self.at = (0, 0, 0)
        self.lens = 66
        self.flat = None  # how wide it sees, when it sees without distance
        self.part = 0  # which of a sign's pictures this is, where one is not enough
        self.random = random.Random(7)

    # ── What a thing is made of ───────────────────────────────────────────
    def matter(self, grey, rough, coat, lit=0):
        m = bpy.data.materials.new("m")
        m.use_nodes = True
        b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (grey, grey, grey, 1)
        b.inputs["Roughness"].default_value = rough
        b.inputs["Coat Weight"].default_value = coat
        b.inputs["Coat Roughness"].default_value = .12
        if lit:
            b.inputs["Emission Color"].default_value = (1, 1, 1, 1)
            b.inputs["Emission Strength"].default_value = lit
        return m

    def glass(self, edge=.95, clear=.05):
        """What is seen at its edges, and through in its middle."""
        m = self.matter(.9, .06, 1)
        t = m.node_tree
        body, end = t.nodes["Principled BSDF"], t.nodes["Material Output"]
        side, bend = t.nodes.new("ShaderNodeLayerWeight"), t.nodes.new("ShaderNodeMapRange")
        side.inputs["Blend"].default_value = .32
        bend.interpolation_type = "SMOOTHERSTEP"
        bend.inputs["To Min"].default_value, bend.inputs["To Max"].default_value = clear, edge
        see, mix = t.nodes.new("ShaderNodeBsdfTransparent"), t.nodes.new("ShaderNodeMixShader")
        t.links.new(side.outputs["Facing"], bend.inputs["Value"])
        t.links.new(bend.outputs["Result"], mix.inputs["Fac"])
        t.links.new(see.outputs[0], mix.inputs[1])
        t.links.new(body.outputs[0], mix.inputs[2])
        t.links.new(mix.outputs[0], end.inputs["Surface"])
        return m

    def empty(self, parent=None, at=(0, 0, 0), turn=(0, 0, 0)):
        o = bpy.data.objects.new("e", None)
        self.sc.collection.objects.link(o)
        return self.place(o, parent, at, turn)

    def place(self, o, parent=None, at=(0, 0, 0), turn=(0, 0, 0), by=1):
        o.location = [v * K for v in at]
        o.rotation_euler = [math.radians(v) for v in turn]
        o.scale = (by, by, by)
        o.parent = parent if parent is not None else getattr(self, "root", None)
        return o

    # ── The pieces ────────────────────────────────────────────────────────
    def slab(self, shape, depth=12, m=None, at=(0, 0, 0), turn=(0, 0, 0), parent=None, bevel=.9, by=1):
        """A flat shape made thick; `at` is its middle."""
        out = []
        for piece in getattr(shape, "geoms", [shape]):
            if piece.geom_type != "Polygon" or piece.area < 1:
                continue
            cu = bpy.data.curves.new("s", "CURVE")
            cu.dimensions, cu.fill_mode = "2D", "BOTH"
            for ring in [piece.exterior, *piece.interiors]:
                pts = list(ring.simplify(.03).coords)[:-1]
                if len(pts) < 3:
                    continue
                s = cu.splines.new("POLY")
                s.points.add(len(pts) - 1)
                s.use_cyclic_u = True
                for q, (x, y) in zip(s.points, pts):
                    q.co = (x * K, y * K, 0, 1)
            b = min(bevel, depth / 2 - .05)
            cu.extrude, cu.bevel_depth, cu.bevel_resolution, cu.offset = (depth / 2 - b) * K, b * K, 4, -b * K
            o = bpy.data.objects.new("s", cu)
            self.sc.collection.objects.link(o)
            cu.materials.append(m or self.light)
            out.append(self.place(o, parent, at, turn, by))
        return out

    def tube(self, points, r=1.2, m=None, closed=False, parent=None, at=(0, 0, 0), turn=(0, 0, 0)):
        """A line made round; a point's fourth number is how thick it is there."""
        cu = bpy.data.curves.new("t", "CURVE")
        cu.dimensions = "3D"
        cu.bevel_depth, cu.bevel_resolution, cu.use_fill_caps = r * K, 5, True
        s = cu.splines.new("POLY")
        s.points.add(len(points) - 1)
        s.use_cyclic_u, s.use_smooth = closed, True
        for q, p in zip(s.points, points):
            q.co = (p[0] * K, p[1] * K, (p[2] if len(p) > 2 else 0) * K, 1)
            q.radius = p[3] if len(p) > 3 else 1
        o = bpy.data.objects.new("t", cu)
        self.sc.collection.objects.link(o)
        cu.materials.append(m or self.light)
        return self.place(o, parent, at, turn)

    def ring(self, R, r=1.2, m=None, parent=None, at=(0, 0, 0), turn=(0, 0, 0), a=0, b=360, ry=None, n=128):
        pts = [((R * math.cos(t)), (ry or R) * math.sin(t), 0) for t in
               (math.radians(a + (b - a) * i / n) for i in range(n + (0 if b - a == 360 else 1)))]
        return self.tube(pts, r, m, b - a == 360, parent, at, turn)

    def ball(self, at, r, m=None, parent=None):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=r * K, segments=64, ring_count=32)
        o = bpy.context.object
        for f in o.data.polygons:
            f.use_smooth = True
        o.data.materials.append(m or self.light)
        return self.place(o, parent, at)

    def lathe(self, side, m=None, parent=None, at=(0, 0, 0), turn=(0, 0, 0), steps=128, flutes=0, sharp=40):
        """A solid turned on its upright axis: [side] is its outline, (r, y)
        from the top down. With flutes, it is cut along like a column."""
        verts, faces = [], []
        for r, y in side:
            for i in range(steps):
                t = 2 * math.pi * i / steps
                k = r - (flutes and r * .085 * (1 - abs(math.cos(flutes * t / 2)) ** .6))
                verts.append((k * math.cos(t) * K, y * K, k * math.sin(t) * K))
        for j in range(len(side) - 1):
            for i in range(steps):
                a, b = j * steps + i, j * steps + (i + 1) % steps
                faces.append((a, b, b + steps, a + steps))
        faces.append(tuple(range(steps - 1, -1, -1)))
        faces.append(tuple(range((len(side) - 1) * steps, len(side) * steps)))
        me = bpy.data.meshes.new("l")
        me.from_pydata(verts, [], faces)
        me.update()
        me.materials.append(m or self.light)
        o = bpy.data.objects.new("l", me)
        self.sc.collection.objects.link(o)
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.normals_make_consistent(inside=False)
        bpy.ops.object.mode_set(mode="OBJECT")
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(sharp))
        o.select_set(False)
        return self.place(o, parent, at, turn)

    def stone(self, at, r, m=None, parent=None, turn=(0, 0, 0)):
        """A ball cut in flat faces."""
        bpy.ops.mesh.primitive_ico_sphere_add(radius=r * K, subdivisions=1)
        o = bpy.context.object
        o.data.materials.append(m or self.light)
        return self.place(o, parent, at, turn)

    def mesh(self, verts, faces, m=None, parent=None, at=(0, 0, 0), turn=(0, 0, 0), smooth=False):
        me = bpy.data.meshes.new("x")
        me.from_pydata([[c * K for c in p] for p in verts], [], faces)
        me.update()
        me.materials.append(m or self.light)
        if smooth:
            for f in me.polygons:
                f.use_smooth = True
        o = bpy.data.objects.new("x", me)
        self.sc.collection.objects.link(o)
        return self.place(o, parent, at, turn)

    def skin(self, shape, z, m=None, thick=2.0, step=.9, **place):
        """A flat shape bent to the heights of `z(x, y)`, its edge whole: a
        net over it, the knots at its edge pulled onto the edge."""
        from shapely.geometry import Point
        from shapely.prepared import prep
        x0, y0, x1, y1 = shape.bounds
        inside, edge = prep(shape), shape.boundary
        n, k = int((x1 - x0) / step) + 3, int((y1 - y0) / step) + 3
        at = lambda i, j: (x0 + (i - 1) * step, y0 + (j - 1) * step)
        held = [[inside.contains(Point(at(i, j))) for j in range(k)] for i in range(n)]
        verts, known, faces = [], {}, []

        def knot(i, j):
            if (i, j) not in known:
                x, y = at(i, j)
                p = Point(x, y)
                if not held[i][j] or edge.distance(p) < step * .45:
                    q = edge.interpolate(edge.project(p))
                    x, y = q.x, q.y
                known[i, j] = len(verts)
                verts.append((x, y, z(x, y)))
            return known[i, j]
        for i in range(n - 1):
            for j in range(k - 1):
                four = ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))
                if sum(held[a][b] for a, b in four) >= 2:
                    faces.append([knot(a, b) for a, b in four])
        o = self.mesh(verts, faces, m, smooth=True, **place)
        import bmesh
        net = bmesh.new()
        net.from_mesh(o.data)
        # Where two knots met on the edge there is no face left between them.
        bmesh.ops.remove_doubles(net, verts=net.verts, dist=step * .22 * K)
        bmesh.ops.dissolve_degenerate(net, edges=net.edges, dist=step * .1 * K)
        bmesh.ops.recalc_face_normals(net, faces=net.faces)
        net.to_mesh(o.data)
        net.free()
        for f in o.data.polygons:
            f.use_smooth = True
        solid = o.modifiers.new("thick", "SOLIDIFY")
        solid.thickness, solid.offset, solid.use_even_offset = thick * K, -1, False
        return o

    def drop(self, at, r):
        """A drop of what `melt` runs together."""
        if not hasattr(self, "_drops"):
            self._drops = bpy.data.metaballs.new("m")
            self._drops.resolution = self._drops.render_resolution = .035
            self._drops.threshold = .6
        e = self._drops.elements.new()
        e.co, e.radius = [c * K for c in at], r * 1.55 * K

    def melt(self, flat=1.0, m=None):
        """The drops, run into one another and pressed `flat`."""
        self._drops.materials.append(m or self.light)
        o = bpy.data.objects.new("m", self._drops)
        self.sc.collection.objects.link(o)
        self.place(o)
        o.scale = (1, 1, flat)
        return o

    # ── The picture ───────────────────────────────────────────────────────
    def area(self, loc, size, power, tall=None):
        if not power:
            return
        lamp = bpy.data.lights.new("l", "AREA")
        lamp.energy, lamp.size = power, size
        if tall:
            lamp.shape, lamp.size_y = "RECTANGLE", tall
        o = bpy.data.objects.new("l", lamp)
        self.sc.collection.objects.link(o)
        o.location = loc
        o.rotation_euler = (-Vector(loc)).to_track_quat("-Z", "Y").to_euler()

    def shoot(self, target):
        self.root.rotation_euler = [math.radians(v) for v in self.turn]
        self.root.location = [v * K for v in self.at]
        self.area(self.key, 1.9, 980)
        self.area((-6, 1.2, -1.8), .6, 190 * self.rim, 5)
        self.area((5.6, 2.2, -2.6), .7, 300 * self.rim, 4)
        self.area((1.5, 1.5, 8), 5, 62 * self.fill)
        w = bpy.data.worlds.new("w")
        self.sc.world = w
        w.use_nodes = True
        w.node_tree.nodes["Background"].inputs[0].default_value = (.004, .004, .004, 1)
        cam = bpy.data.cameras.new("c")
        cam.lens = self.lens
        if self.flat:
            cam.type, cam.ortho_scale = "ORTHO", self.flat
        o = bpy.data.objects.new("c", cam)
        self.sc.collection.objects.link(o)
        o.location = (0, 0, 14 if self.flat else 10.4)
        self.sc.camera = o
        r = self.sc.render
        r.engine = "CYCLES"
        r.resolution_x = r.resolution_y = SIZE
        r.film_transparent = True
        r.image_settings.color_mode, r.image_settings.color_depth = "RGBA", "16"
        c = self.sc.cycles
        c.samples, c.use_denoising, c.max_bounces, c.transparent_max_bounces = SM, True, 5, 16
        r.threads_mode, r.threads = "FIXED", int(os.environ.get("THREADS", 4))
        self.sc.view_settings.view_transform = "Standard"
        self.sc.view_settings.exposure = -.2
        r.filepath = str(target)
        bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    import signs
    import steps
    scenes = {**signs.SIGNS, **steps.STEPS}
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or list(scenes):
        for part in range(signs.PARTS.get(name, 1)):
            target = out / f"{name.replace('/', '+')}{'~' * part}.png"
            if target.exists():
                continue
            s = Stage()
            s.part = part
            scenes[name](s)
            s.shoot(target)
            print("made", name, flush=True)
