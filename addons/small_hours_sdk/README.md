# Small Hours SDK · Godot 4.7+

Copy `addons/small_hours_sdk` into your project. Enable **Small Hours SDK** in
**Project Settings → Plugins**. Both nodes also work as scripts without editor registration.
The add-on has no autoload, network, artwork or external script dependencies.

## Switch two finishes and cull distant geometry

Add **SmallHoursLODAndMood** to your scene. Drag a MeshInstance3D into **Detail**.
For a second LOD, place a lighter mesh beside it at the same transform with matching
bounds and assign **Proxy Mesh**. Keep both visible. Assign **Primary** and
**Alternate** materials. The defaults switch at 35 m and cull at 120 m.

Call `$SmallHoursLODAndMood.toggle_mood()` or set `use_alternate` directly.
Each finish overrides every surface. An empty finish clears the override.
The component owns the instances’ material overrides and visibility ranges.
Use dedicated mesh instances. Call `configure_ranges()` after changing distances.
A zero cull distance disables the far cut. A nonzero cut must exceed the switch
distance when both meshes are present. Invalid ranges return false without edits.
Godot uses distance to each bounding box center, so differing centers can cause gaps.

For three levels assign **Far Mesh** and choose **Far At** between **Switch At**
and the far cut (if enabled). For multi-material ArrayMeshes, leave **Primary**
and **Alternate** empty. Fill **Primary Surfaces** and **Alternate Surfaces**
with the authored surface names as keys. The same names can occur in any order
at each level. A missing key clears that surface override. Whole-mesh materials
take precedence. See [Fjordhold](https://github.com/yaotao3000/small-hours-rpg-starter-kit/tree/v2.3.0/examples/godot4/07_3d_dual_season_modular_showcase/) for a working example.

## Show an inventory stack

Add **SmallHoursItemCount** under a Control. Attach this script to the Control
and press F6. The label displays “HP vial × 3”.

```gdscript
extends Control

func _ready() -> void:
    $SmallHoursItemCount.set_count(3)
```

For automatic updates, set **Item Id** and **Caption**. With the optional
[Godot SDK adapter](https://github.com/yaotao3000/small-hours-rpg-starter-kit/tree/v2.3.0/sdk/godot4)
installed, replace the line in `_ready()` with the following.

```gdscript
    var bag := SmallHoursInventoryModel.new()
    $SmallHoursItemCount.bind_inventory(bag)
    bag.add_item("hp_vial", 3, {"hp": 30})
    bag.use_item("hp_vial")
```

The label now reads “HP vial × 2”. Rebinding disconnects the previous inventory.
Pass `null` to disconnect and reset the count. Keep the included [MIT license](LICENSE).
