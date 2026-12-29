"""Offline behavior tests with host API stand-ins. No engine or PBR assets required."""
import importlib.util
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace as Object
import unittest
from unittest.mock import patch

TOOLS = Path(__file__).resolve().parents[1] / "tools/3d-pipeline"


def load_tool(stem, **modules):
    spec = importlib.util.spec_from_file_location(stem, TOOLS / (stem + ".py"))
    tool = importlib.util.module_from_spec(spec)
    with patch.dict(sys.modules, modules):
        spec.loader.exec_module(tool)
    return tool


class Texture:
    def __init__(self, name):
        self.name = name
        self.changes = 0
        self.props = dict(srgb=True, compression_settings="Default", flip_green_channel=False)

    def get_name(self):
        return self.name

    def modify(self):
        self.changes += 1

    def get_editor_property(self, key):
        return self.props[key]

    def set_editor_property(self, key, value):
        self.props[key] = value


class UnrealTests(unittest.TestCase):
    def setUp(self):
        self.maps = [Texture("T_Brick_Wall_ORM_Wet"), Texture("Moss_Normal"), Texture("Unrelated")]
        self.log = []
        api = Object(TextureCompressionSettings=Object(TC_MASKS="Masks", TC_NORMALMAP="Normal"),
                     Texture2D=Texture, StaticMesh=type("StaticMesh", (), {}),
                     EditorUtilityLibrary=Object(get_selected_assets=lambda: self.maps),
                     log=self.log.append, log_warning=self.log.append)
        self.tool = load_tool("ue5_orm_material_validator", unreal=api)

    def test_read_only(self):
        counts = self.tool.run(manifest=None)
        self.assertEqual((counts["CHECK"], counts["SKIP"]), (2, 1))
        self.assertTrue(all(m.changes == 0 and m.props["srgb"] for m in self.maps))

    def test_roles_and_idempotent_fixes(self):
        orm, normal, other = self.maps
        rules = self.tool.texture_rules(orm.name, None)
        for _ in range(2):
            self.tool.audit_texture(orm, rules, True)
        self.assertEqual((orm.changes, orm.props["srgb"], orm.props["compression_settings"]), (1, False, "Masks"))
        self.assertNotIn("flip_green_channel", self.tool.texture_rules(normal.name, None))
        self.assertTrue(self.tool.texture_rules("Wall_NormalGL", "DirectX")["flip_green_channel"])
        self.assertFalse(self.tool.texture_rules("Wall_NormalDX", "OpenGL")["flip_green_channel"])
        self.assertFalse(self.tool.texture_rules(other.name, None))

    def test_scale(self):
        ref = self.tool.expected_cm({"minimum": [-1, 0, 0], "maximum": [1, 3, 4]})
        self.assertTrue(self.tool.matches_scale([300, 201, 400], ref))
        self.assertFalse(self.tool.matches_scale([200, 400, 300], ref))
        self.assertFalse(self.tool.matches_scale([2, 3, 4], ref))
        with self.assertRaises(ValueError):
            self.tool.expected_cm({"size_cm": [1, float("nan"), 1]})


class Images(list):
    def load(self, path, check_existing):
        image = Object(filepath=path, source="FILE", is_dirty=False, packed_file=None,
                       library=None, colorspace_settings=Object(name="sRGB"), alpha_mode="STRAIGHT")
        self.append(image)
        return image


class BlenderTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.images = Images()
        api = Object(data=Object(filepath="", images=self.images),
                     path=Object(abspath=lambda name, library: name))
        self.tool = load_tool("blender_dual_mood_swapper", bpy=api)
        self.nodes = []
        mat = Object(as_pointer=lambda: 1, library=None, node_tree=Object(nodes=self.nodes))
        self.objects = [Object(material_slots=[Object(material=mat)] * 2)]
        for name in ("Brick_ORM.png", "Brick_BaseColor.png"):
            path = self.root / "Dry/Brick" / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.touch()
            self.nodes.append(Object(type="TEX_IMAGE", image=self.images.load(str(path), False)))
        self.images[0].colorspace_settings.name = "Non-Color"
        (self.root / "Wet/Brick").mkdir(parents=True)

    def test_nested_day_night(self):
        self.assertEqual(self.tool.counterpart(Path("/maps/Day/A/x.png")), Path("/maps/Night/A/x.png"))
        self.assertIsNone(self.tool.counterpart(Path("/maps/Other/x.png")))

    def test_missing_pair_leaves_selection_intact(self):
        (self.root / "Wet/Brick/Brick_ORM.png").touch()
        with self.assertRaises(FileNotFoundError):
            self.tool.swap(self.objects)
        self.assertEqual([n.image for n in self.nodes], self.images)

    def test_round_trip_shared_material(self):
        originals = list(self.images)
        for image in originals:
            self.tool.counterpart(Path(image.filepath)).touch()
        self.assertEqual(self.tool.swap(self.objects), 2)
        self.assertEqual(self.nodes[0].image.colorspace_settings.name, "Non-Color")
        self.assertIn("/Wet/", self.nodes[1].image.filepath)
        self.assertEqual(self.tool.swap(self.objects), 2)
        self.assertEqual([n.image for n in self.nodes], originals)
        self.assertEqual(len(self.images), 4)


if __name__ == "__main__":
    unittest.main()
