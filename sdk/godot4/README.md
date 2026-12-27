# Small Hours · Godot 4 adapter · v2.1.0

Nine GDScript modules for Godot 4.7+ Forward+.
The code-only ZIP includes script UIDs. Artwork and scenes ship separately.

## Install in three steps

1. Extract the ZIP beside `project.godot`. Keep `sdk/godot4/` and the
   `.gd.uid` files together. Replace older copies to avoid duplicate classes.
2. Open the project and let Godot finish scanning the scripts.
   The classes register automatically. No autoload is required.
3. Attach the script below to a new Node, save the scene and press **F6**.
   The Output panel should show `HP 92` without any artwork installed.

```gdscript
extends Node

func _ready() -> void:
    var bag := SmallHoursInventoryModel.new()
    bag.add_item("hp_vial", 1, {"hp": 30})
    bag.use_item("hp_vial")
    print("HP ", bag.hp)
```

## Add a pack

Extract each pack to its own folder under `res://packs/`.
Keep any `pack.json` beside the files it describes. Wait for import,
then run `SmallHoursPackRegistry.discover_all()` to inspect the records.

[Full SDK and six example scenes](https://github.com/yaotao3000/small-hours-rpg-starter-kit) · [8-Chapter Developer Handbook](https://github.com/yaotao3000/small-hours-rpg-starter-kit/blob/main/docs/00-HANDBOOK-INDEX.md)

## Compatible Drop-In Asset Packs & Storefronts

- [Brand Hub · 360° previews](https://small-hours-assets.vercel.app/) · [Free library](https://small-hours-assets.vercel.app/free)
- [itch.io · Bundles, 2D, 3D & audio](https://yaotao3000.itch.io/)
- [Fab · Modular 3D & UI](https://www.fab.com/sellers/Small%20Hours)
- [CGTrader · FBX & 3D](https://www.cgtrader.com/designers/jamesyao64)
- [Fantasy RPG v3.0 Complete Studio Bundle](https://itch.io/s/249201/small-hours-fantasy-rpg-v30-complete-studio-bundle)

## License and support

Keep the [MIT code license](../LICENSE) with copies of the adapter.
Asset packs have their own terms. [Small Hours support](https://small-hours-assets.vercel.app/unity-support)
