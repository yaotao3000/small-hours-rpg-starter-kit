# 03 · Icons, sprites and 2D art

## Plan IDs before importing pixels

Use the filename stem as a content ID. Keep `hp_vial` in inventory data and choose the native resolution at the point of use. The starter exposes 32 painted icons. The Complete collection has 128 logical IDs including the overlapping starter set. A 600-icon bundle benefits from category folders and paging. The public repo includes only the free collection.

When combining the [256-Icon Mega Bundle](https://itch.io/s/237689/256-hand-painted-rpg-icons-mega-bundle-4-packs) with sets from the [itch.io icon library](https://yaotao3000.itch.io/), check for duplicate stems before import.

```text
packs/armory/icons/
    64x64/01_weapons/copper_axe.png
    128x128/01_weapons/copper_axe.png
    128x128/06_skills/fire_wall.png
    06_skills/ward.svg
```

The category is the nearest non-size directory. Godot lowercases stems, supports PNG and SVG, and searches substrings. Spaces match underscores. Identical stems at different sizes are variants. A later file for the same stem and size replaces that size, so prefix colliding IDs with a meaningful noun. Do not expect two unrelated `fire.png` files to coexist under one ID.

| Request | Candidates | Result |
| --- | --- | --- |
| 64 | 64, 128 | 64 native |
| 96 | 64, 128 | 128 downsampled |
| 256 | 64, 128 | 128 upscaled |
| 64 | none | null, allowing a game-specific fallback |

A resolution directory takes priority over header inference. PNGs without such a hint can be indexed using the IHDR width in a source checkout. SVGs use their imported raster scale and a default 64 hint. Put multiple SVG rasterizations into explicit size directories if scale matters in a build.

```gdscript
extends Control
var atlas := SmallHoursIconAtlas.new()

func _ready() -> void:
    print(atlas.list_icons("01_weapons"))
    print(atlas.search_icons("gold coin"))
    var preview := TextureRect.new()
    preview.texture = atlas.get_icon("lantern", 128)
    preview.position = Vector2(24, 128)
    add_child(preview)
    for state in ["normal", "hover", "selected", "gold", "arcane"]:
        var slot := atlas.build_rarity_slot("lantern", state)
        slot.position.x = (get_child_count() - 1) * 96
        add_child(slot)
```

## Rarity slot composition

| API value | Frame stem | Use |
| --- | --- | --- |
| normal | slot_normal | ordinary inventory |
| hover | slot_hover | pointer or focus preview |
| selected | slot_selected | persistent selection |
| gold | slot_rarity_gold | high-value item |
| arcane | slot_rarity_arcane | magical item |

The 88 × 88 frame holds a 64 × 64 image inset by 12 on every side. Decorative children ignore pointer events. Put the result inside a Button for keyboard and controller access. Add quantity text as a separate topmost Label. Keep two pieces of state for selected and hovered IDs. When hover ends, restore the selected or rarity treatment. The [live browser](../examples/godot4/03_icon_browser_and_rarity_slots/icon_browser.gd) pages 32 IDs at a time and leaves the search field outside the rebuilt subtree to preserve keyboard focus.

For Unity select the parent icon folder and run the batch importer. The generated catalog keeps every source record and indexes the largest sprite per case-insensitive ID. Duplicate equal widths resolve to the first ordinal path. Set fallback in the catalog Inspector. Query `catalog.GetIcon("lantern")` and enumerate `catalog.Filter("06_skills")`. The Unity batch tool accepts square PNGs at 64, 128 and 256 only. Rasterize vector sources deliberately before using it. A mixed PBR directory is a poor selection because a small square mask can look like an icon.

## Pick a sampling policy

| Art and output | Godot drawing node | Unity import | Additional guard |
| --- | --- | --- | --- |
| Pixel character at 3× | TEXTURE_FILTER_NEAREST | Point, no mipmaps | Integral scale and snapped camera |
| Painted inventory at 1× | TEXTURE_FILTER_LINEAR | Bilinear, no mipmaps | Clamp and preserve alpha |
| Painted portrait scaled down | Linear | Bilinear, preserve aspect | Crop to a square before masking |
| A distant textured 3D plane | Material filter with mipmaps | Trilinear as appropriate | Check oblique angles on target GPU |

Interpolation mixes neighbors. It smooths brushwork but can turn a one-pixel outline into a soft band. Nearest alone cannot fix inconsistent pixel widths at a fractional viewport scale. Align the camera and sprite to the same pixel grid. The Godot helper infers pixel art from `pixel` in the source path. Pass a Boolean override for generated textures and AtlasTexture regions without a resource path.

## Tile extraction and animation

The slicer walks columns within each row, starts at the top left and drops incomplete trailing cells. A 384 × 384 source split into 128 × 128 produces nine views on one texture. Index 5 has origin (256,128). The real starter portrait below is a geometry fixture. For a walk cycle substitute a uniformly spaced strip, with one animation per source or choose a subset of cells yourself.

```gdscript
extends Node2D

func _ready() -> void:
    var atlas := preload("res://art/rowan.png")
    var cells := SmallHoursSpriteAdapter.slice_grid(atlas, Vector2i(128, 128))
    assert(cells.size() == 9)
    var actor := AnimatedSprite2D.new()
    actor.sprite_frames = SmallHoursSpriteAdapter.build_sprite_frames(
        atlas, Vector2i(128, 128), 8.0, "inspect")
    SmallHoursSpriteAdapter.apply_filter(actor, atlas, false)
    actor.position = Vector2(120, 120)
    add_child(actor)
    actor.play("inspect")
```

For a 16-column tilesheet, index a specific tile using `row * 16 + column`. Atlas regions describe visual samples only. Define collisions, terrain transitions and navigation in a TileSetAtlasSource for actual TileMapLayer gameplay. If your sheet uses gutters or irregular trimming, specify regions explicitly. For example, a 32 px cell with a 2 px outer margin and a 1 px gap starts at `Vector2(2 + column * 33, 2 + row * 33)`. In Unity use Sprite Mode Multiple and Sprite Editor’s Grid By Cell Size with the corresponding padding and offset.

## Portraits and scenery

The portrait helper builds a 224 px holder, centers a 184 px opening and draws the rim last. Use a square crop for predictable UV masking. Scale the holder uniformly. Each parallax layer uses a horizontal repeat and a relative scroll speed. Order sources from far to near. With two sources, the speeds are one-third and two-thirds of camera travel.

```gdscript
extends Node2D

func _ready() -> void:
    var layers: Array[Texture2D] = [preload("res://art/tavern.png")]
    var scenery := SmallHoursSpriteAdapter.setup_parallax_backdrop(self, layers, false)
    scenery[0].autoscroll = Vector2(-4, 0)
    var portrait := SmallHoursSpriteAdapter.frame_portrait(
        preload("res://art/bram.png"), preload("res://ui_kit/portrait_frame.png"))
    add_child(portrait)
    portrait.position = Vector2(48, 48)
```

The tavern is a single illustration. Stop the example before reaching a repeat seam or substitute seamless scenery for continuous scrolling. For a static HUD, put the portrait on a CanvasLayer so camera motion affects only the world.

[Contents](00-HANDBOOK-INDEX.md) · [Next chapter](04-3D-PBR-RIGGING-AND-ANIMATION.md)
