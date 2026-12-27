# Small Hours Drop-In Pack Specification

Every Small Hours free starter and paid expansion pack follows the exact same `packs/<pack_id>/pack.json` convention so you **never have to rewrite boilerplate code** when expanding from free starters to full packs.

## Adding a Paid or Custom 3D Pack (Zero Code Changes)
1. Copy your extracted GLB file(s) into `packs/<your_pack_name>/`.
2. Add a `pack.json` next to them:
```json
{
  "id": "3d_paladin_lich_v3",
  "title": "Radiant Paladin & Obsidian Lich Boss v3.0",
  "kind": "model_3d",
  "version": "3.0.0",
  "models": [
    { "name": "Radiant Paladin", "glb": "res://packs/3d_paladin_lich_v3/SH_RadiantPaladin_v3.glb", "triangles": 23148, "scale": 1.0 },
    { "name": "Obsidian Lich Boss", "glb": "res://packs/3d_paladin_lich_v3/SH_ObsidianLich_v3.glb", "triangles": 24424, "scale": 1.0 }
  ]
}
```
3. Press **F5** in Godot 4.7+ — `SmallHoursPackRegistry` automatically loads the new models and all animation clips in the unified 3D stage.

## Unity 6 URP Setup
- Place `core/unity6/Editor/SmallHours_Unity9SliceAutoSetup.cs` inside any `Assets/.../Editor/` folder in your Unity 6 project to configure 9-slice Sprite borders automatically in one click.
- Attach `core/unity6/Runtime/SmallHours_AnimStageController.cs` to any Small Hours Hero, Monster, or Dungeon Trap prefab.
