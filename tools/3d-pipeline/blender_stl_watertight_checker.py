"""Small Hours | Blender 4.x | Inspect active geometry or a folder of STL files.

In Object Mode select one mesh, open this script in the Text Editor and Run Script.
For batch mode set FOLDER below, or use Blender's -- separator (see README).
One coordinate unit is one millimetre. No scene edits, welding tolerance or repairs.
"""
import math
from pathlib import Path
import struct
import sys

import bmesh
import bpy

FOLDER = ""  # For example "//print_samples" relative to a saved .blend.
BED_TOLERANCE_MM = 0.001
FACET = struct.Struct("<12fH")  # Stored normal, three XYZ corners and attribute bytes.


def triangles(path):
    """Read untouched STL winding. Some binary files also start with 'solid'."""
    with path.open("rb") as stream:
        header = stream.read(84)
        if len(header) == 84:
            count = struct.unpack_from("<I", header, 80)[0]
            if path.stat().st_size == 84 + count * FACET.size:
                for _ in range(count):
                    record = FACET.unpack(stream.read(FACET.size))
                    # Recompute normals from the corners, ignoring exporter hints.
                    yield record[3:6], record[6:9], record[9:12]
                return

        stream.seek(0)
        # Accept ASCII triangle facets only. Never drop a broken final face.
        state = "solid"
        for raw in stream:
            fields = raw.decode("ascii").strip().split()
            if not fields:
                continue
            word = fields[0].lower()
            if word == "solid" and state == "solid":
                state = "facet"
            elif word == "facet" and state == "facet":
                corners = []
                state = "outer"
            elif word == "outer" and state == "outer" and fields[1:] == ["loop"]:
                state = "vertex"
            elif word == "vertex" and state == "vertex" and len(fields) == 4:
                corners.append(tuple(map(float, fields[1:])))
                if len(corners) == 3:
                    state = "endloop"
            elif word == "endloop" and state == "endloop":
                state = "endfacet"
            elif word == "endfacet" and state == "endfacet":
                yield tuple(corners)
                state = "facet"
            elif word == "endsolid" and state == "facet":
                state = "solid"
            else:
                raise ValueError("malformed STL facet")
        if state != "solid":
            raise ValueError("truncated ASCII STL")


def read_stl(bm, path):
    """Join equal coordinates only. A merge radius could conceal a real seam."""
    vertices = {}
    for triangle in triangles(path):
        face = []
        for xyz in triangle:
            if not all(map(math.isfinite, xyz)):
                raise ValueError("non-finite STL coordinate")
            if xyz not in vertices:
                vertices[xyz] = bm.verts.new(xyz)
            face.append(vertices[xyz])
        # BMesh rejects duplicate faces and repeated vertices. Surface the error.
        bm.faces.new(face)


def shell_volumes(bm):
    """Find edge-connected shells so a large positive shell cannot hide an inversion."""
    remaining = set(bm.faces)
    while remaining:
        stack = [remaining.pop()]
        origin = stack[0].verts[0].co.copy()
        volume = 0.0
        while stack:
            face = stack.pop()
            # Signed pyramid volume relative to a nearby point reduces cancellation.
            height = face.normal.dot(face.verts[0].co - origin)
            volume += height * face.calc_area() / 3.0
            for edge in face.edges:
                for neighbour in edge.link_faces:
                    if neighbour in remaining:
                        remaining.remove(neighbour)
                        stack.append(neighbour)
        yield volume


def inspect_mesh(bm):
    """Boundary edges also count as non-manifold. Never sum these two columns."""
    if not bm.faces or not bm.verts:
        raise ValueError("empty mesh")
    bm.normal_update()
    if any(not all(map(math.isfinite, vertex.co)) for vertex in bm.verts):
        raise ValueError("non-finite mesh coordinate")
    boundary = sum(e.is_boundary for e in bm.edges)
    bad_edges = sum(not e.is_manifold for e in bm.edges)
    bad_vertices = sum(not v.is_manifold for v in bm.verts)
    winding = sum(e.is_manifold and not e.is_contiguous for e in bm.edges)
    flat = sum(f.calc_area() <= 0 for f in bm.faces)
    bed = min(v.co.z for v in bm.verts)
    volume = bm.calc_volume(signed=True)
    shells = list(shell_volumes(bm))
    inverted = sum(not math.isfinite(v) or v <= 0 for v in shells)
    ok = (not any((boundary, bad_edges, bad_vertices, winding, flat, inverted))
          and abs(bed) <= BED_TOLERANCE_MM and math.isfinite(volume) and volume > 0)
    return ok, (f"{boundary:5} {bad_edges:6} {bad_vertices:6} {winding:5} {flat:5} "
                f"{inverted:3}/{len(shells):<3} {bed:10.5f} {volume:14.4f}")


def audit(path=None):
    """Always free the temporary BMesh, including after an invalid facet."""
    bm = bmesh.new()
    try:
        if path is not None:
            read_stl(bm, path)
        else:
            obj = bpy.context.active_object
            if obj is None or obj.type != "MESH" or obj.mode != "OBJECT":
                raise ValueError("select one mesh in Object Mode")
            graph = bpy.context.evaluated_depsgraph_get()
            bm.from_object(obj, graph)
            # Evaluate modifiers, parenting, translations and mirrored scales.
            bm.transform(obj.evaluated_get(graph).matrix_world)
        return inspect_mesh(bm)
    finally:
        bm.free()


def run(folder=""):
    """Report every file, including malformed ones. An empty batch cannot pass."""
    sources = [None]
    if folder:
        root = Path(bpy.path.abspath(str(folder))).expanduser()
        if not root.is_dir():
            print("FAIL | Missing STL directory", root)
            return False
        sources = sorted(p for p in root.iterdir() if p.is_file() and p.suffix.lower() == ".stl")
        if not sources:
            print("FAIL | No STL files in", root)
            return False

    print("Test  Open  Bad E  Bad V  Wind  Flat Inv/Tot   Min Z mm     Signed mm³  Source")
    passed = 0
    for source in sources:
        label = source.name if source else getattr(bpy.context.active_object, "name", "Active mesh")
        try:
            ok, row = audit(source)
        except (ValueError, RuntimeError, OSError, OverflowError, struct.error) as error:
            ok, row = False, str(error)
        print("PASS" if ok else "FAIL", row, label)
        passed += int(ok)
    print(f"Small Hours | {passed}/{len(sources)} PASS | {len(sources) - passed} FAIL")
    return passed == len(sources)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    success = run(args[0] if args else FOLDER)
    # Never exit an interactive editor. Use --python-exit-code 1 for batch CI.
    if bpy.app.background and not success:
        raise RuntimeError("STL checks failed")
