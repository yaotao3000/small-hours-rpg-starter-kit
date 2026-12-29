"""Exercise Blender QA with small host doubles and real STL records, without Blender."""
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
import struct
from tempfile import TemporaryDirectory
from types import SimpleNamespace as Object
import unittest
from unittest.mock import Mock, patch

if __package__:
    from .test_pipeline import load_tool
else:
    from test_pipeline import load_tool


class Point(tuple):
    def __new__(cls, z):
        return super().__new__(cls, (0.0, 0.0, z))

    @property
    def z(self):
        return self[2]


class StlTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.vertex = Object(co=Point(0), is_manifold=True)
        self.edge = Object(is_boundary=False, is_contiguous=True, is_manifold=True)
        self.face = Object(calc_area=lambda: 1.0)
        self.mesh = Object(verts=[self.vertex], edges=[self.edge], faces=[self.face],
                           calc_volume=Mock(return_value=8.0), normal_update=Mock(),
                           free=Mock(), transform=Mock(), from_object=Mock())
        obj = Object(mode="OBJECT", type="MESH", evaluated_get=lambda graph: Object(matrix_world=42))
        host = Object(context=Object(active_object=obj, evaluated_depsgraph_get=lambda: 7),
                      path=Object(abspath=str))
        self.tool = load_tool("blender_stl_watertight_checker", bpy=host,
                              bmesh=Object(new=lambda: self.mesh))
        shells = patch.object(self.tool, "shell_volumes", return_value=[8.0])
        self.shells = shells.start()
        self.addCleanup(shells.stop)

    def test_active_world_transform_and_cleanup(self):
        self.assertTrue(self.tool.audit()[0])
        self.mesh.from_object.assert_called_once()
        self.mesh.transform.assert_called_once_with(42)
        self.mesh.calc_volume.assert_called_once_with(signed=True)
        self.mesh.free.assert_called_once()

    def test_topology_flags_and_degenerate_face(self):
        for obj, flag, value in [(self.edge, "is_boundary", True), (self.edge, "is_manifold", False),
                                 (self.edge, "is_contiguous", False), (self.vertex, "is_manifold", False),
                                 (self.face, "calc_area", lambda: 0.0)]:
            with self.subTest(flag=flag), patch.object(obj, flag, value):
                self.assertFalse(self.tool.audit()[0])

    def test_bed_both_directions_and_invalid_numbers(self):
        for z in (-0.002, 0.002, float("nan"), float("inf")):
            self.vertex.co = Point(z)
            if abs(z) == 0.002:
                self.assertFalse(self.tool.audit()[0])
            else:
                with self.assertRaises(ValueError):
                    self.tool.audit()
        self.assertEqual(self.mesh.free.call_count, 4)

    def test_volume_and_inverted_shell(self):
        for volume in (0.0, -1.0, float("nan")):
            self.mesh.calc_volume.return_value = volume
            self.assertFalse(self.tool.audit()[0])
        self.mesh.calc_volume.return_value = 8.0
        self.shells.return_value = [9.0, -1.0]
        self.assertFalse(self.tool.audit()[0])

    def test_binary_solid_header_and_ascii(self):
        path = self.root / "one.stl"
        corners = ((0, 0, 0), (1, 0, 0), (0, 1, 0))
        path.write_bytes(b"solid".ljust(80) + struct.pack("<I12fH", 1, 0, 0, 1, *sum(corners, ()), 0))
        self.assertEqual(list(self.tool.triangles(path)), [corners])
        path.write_text("solid a\nfacet normal 0 0 1\nouter loop\nvertex 0 0 0\nvertex 1 0 0\n"
                        "vertex 0 1 0\nendloop\nendfacet\nendsolid a\n")
        self.assertEqual(list(self.tool.triangles(path)), [corners])
        path.write_text("solid a\nfacet normal 0 0 1\n")
        with self.assertRaises(ValueError):
            list(self.tool.triangles(path))

    def test_batch_continues_after_failure(self):
        with redirect_stdout(StringIO()) as output:
            self.assertFalse(self.tool.run(self.root))
            for name in ("a.STL", "b.stl", "ignored.blend"):
                (self.root / name).touch()
            with patch.object(self.tool, "audit", side_effect=[ValueError("broken"), (True, "clean")]):
                self.assertFalse(self.tool.run(self.root))
        self.assertIn("1/2 PASS", output.getvalue())
        self.assertIn("broken a.STL", output.getvalue())
        self.assertIn("clean b.stl", output.getvalue())


if __name__ == "__main__":
    unittest.main()
