# Modular PBR tools

Use each [MIT](LICENSE) script independently. Start with a single module before
processing a scene. These tools work with your own assets and require no download
from a storefront.

## Unreal Engine 5 · Audit a selection

Enable **Python Editor Script Plugin** and **Editor Scripting Utilities**. In the
Content Browser, select Texture2D and StaticMesh assets. Choose **Tools → Execute
Python Script** and run [ue5_orm_material_validator.py](ue5_orm_material_validator.py).
Filter the Output Log for `[Small Hours]`.

| Filename ending | Expected import settings |
| --- | --- |
| `_ORM`, `_Roughness` | Linear, Masks compression. ORM convention is red AO, green roughness, blue metallic. |
| `_NormalGL`, `_NormalDX` | Linear, Normalmap compression. Flip green for OpenGL (+Y), leave it off for DirectX (−Y). |
| `_Normal`, `_NRM`, `_N` | Same compression. Set `NORMAL_SOURCE` to `"OpenGL"` or `"DirectX"` only if the source convention is known. |

An optional `_Day`, `_Night`, `_Dry` or `_Wet` may follow the role. Unknown names
are skipped. The validator checks import properties. Check the actual pixel
channels, normal direction and material wiring in your scene.

To check scale, put an optional `ASSET_MANIFEST.json` beside the script.
Use local X/Y/Z extents in centimeters or Z-up min/max bounds in meters.

```json
{
  "assets": {
    "Wall_01": {"size_cm": [400, 20, 300]},
    "Arch": {"minimum": [-1, -0.15, 0], "maximum": [1, 0.15, 3]}
  }
}
```

Exact mesh names take precedence. `SM_Wall_01_LOD0` also matches `Wall_01`.
XY interchange is allowed. The per-axis tolerance is 1% or 0.5 cm, whichever
is larger. Unlisted meshes report measured dimensions as unverified.

The default run is read-only. To apply texture fixes, set `APPLY_FIXES = True`
in your local copy and rerun. Review the transaction before saving. No mesh
rescaling, content save or material graph edits are performed.

## Blender 4.x / 5.x · Switch a finish

Put matching unpacked files in sibling folders. For example, pair
`//maps/Day/Brick/Wall_ORM.png` with `//maps/Night/Brick/Wall_ORM.png`.
The same layout works for Dry and Wet. Edit `PAIRS` for other folder names.

1. Select the objects whose local materials you want to change. Make shared
   materials single-user first if unselected objects should keep the old finish.
2. Open [blender_dual_mood_swapper.py](blender_dual_mood_swapper.py) in the
   Scripting workspace. Click **Run Script**. Run again to switch back.
3. Inspect the result in Material Preview. Each paired map switches to its
   opposite, so start with one consistent finish for a uniform scene change.

The script checks for missing counterparts before changing any image nodes.
It keeps color space and alpha mode, skips packed and linked images, and only
visits top-level Image Texture nodes. It leaves lighting, shader links, texture
files and the saved blend file untouched. Save dirty images before running.

## Godot 4.7+ · Switch and cull

Attach [godot4_lod_and_mood_switcher.gd](godot4_lod_and_mood_switcher.gd)
to a Node outside this repository's ignored tools folder, or install the
[add-on](../../addons/small_hours_sdk/). Assign a detailed mesh, an optional
proxy and two materials. Call `toggle_mood()` to swap references. The renderer
handles distance ranges, with no GDScript frame loop or per-frame allocation.

## Verification

Run `python3 verification/test_pipeline.py` in the repository root for offline
tests using stand-ins for the two Python host APIs. Run the Godot test after
import with `godot --headless --audio-driver Dummy --script res://verification/test_addon.gd`.
Verify imports and shading in your target editors before production use.
