# 02 · Nine-slice UI and theming

## A border is a source measurement

A nine-slice control divides one PNG into four rigid corners, four edges stretching on one axis, and a center stretching on two. Keep transparent padding around the image. Trimming a transparent 6 px edge changes the coordinate origin of every cut.

```text
               left       flexible       right
             +--------+----------------+--------+
        top  | corner | horizontal     | corner |
             +--------+----------------+--------+
             |        |                |        |
             |vertical|     center     |vertical|
             |        |                |        |
             +--------+----------------+--------+
     bottom  | corner | horizontal     | corner |
             +--------+----------------+--------+
```

For a stretchable panel, reserve at least **L + R + 1** by **T + B + 1** at native scale. A 44 px parchment cut needs 89 × 89 minimum. A gold button needs 39 × 29 before text padding. Keep content margins separate. The style cache sets content margins to zero so a 19 px decorative button edge does not dictate the position of a controller glyph. Add a MarginContainer for text.

| Source | Godot | Unity |
| --- | --- | --- |
| Four source distances | Vector4i(L, T, R, B) in the SDK | Vector4(L, B, R, T) in TextureImporter |
| Asymmetric test, L=4 T=7 R=12 B=19 | (4, 7, 12, 19) | (4, 19, 12, 7) |
| Sliced art | StyleBoxTexture or NinePatchRect | Full Rect Sprite and Image.Type.Sliced |
| Fixed art | TextureRect with aspect preserved | Image.Type.Simple with Preserve Aspect |
| Text padding | MarginContainer or style content offsets | Child RectTransform offsets or LayoutGroup padding |

Assign by name in a visual editor. When using [Unity spriteBorder](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/TextureImporter-spriteBorder.html), swap the second and fourth components. Symmetric cuts can conceal this bug for an entire project. Keep an asymmetric fixture in your tests.

## Godot from a blank Control

```gdscript
extends Control
var engine := SmallHoursThemeEngine.new()

func _ready() -> void:
    if not engine.apply_theme_to_tree(self, "lantern_walnut"):
        return
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(480, 240)
    add_child(panel)
    var center := CenterContainer.new()
    panel.add_child(center)
    var button := Button.new()
    button.text = "Change season"
    button.custom_minimum_size = Vector2(240, 58)
    center.add_child(button)
    button.pressed.connect(cycle_skin)

func cycle_skin() -> void:
    var names := engine.specs.keys()
    for i in names.size():
        if theme == engine.build_theme(names[i]):
            engine.apply_theme_to_tree(self, names[(i + 1) % names.size()])
            return
```

The root theme is inherited. A local style override remains active after a switch. If you assign `engine.style("walnut_header", id)` manually, update that override when changing the ID. Duplicate cached styles before per-instance edits. Use `engine.refresh()` after newly imported files appear and reapply your theme. The [workshop](../examples/godot4/02_nine_slice_theme_builder/theme_builder.gd) demonstrates both inherited and manually overridden controls.

| Theme ID | Unity name | Required installation |
| --- | --- | --- |
| lantern_walnut | LanternWalnut | Free starter or Complete |
| moonlit_arcane | MoonlitArcane | Complete |
| emerald_grove | EmeraldGrove | Complete |

For Moonlit Arcane and Emerald Grove, see [Lantern & Parchment UI](https://yaotao3000.itch.io/lantern-parchment-fantasy-rpg-ui). The [Brand Hub](https://small-hours-assets.vercel.app/) has interactive previews.

For Complete, copy just the JSON, ui_themes and optional icon folder into one directory. Keep the PNG paths exactly as shipped. The parser reads `version: 1`, then each object in `sprites`. The icon list belongs to the icon catalog. A minimal row has path, width, height, left, top, right, bottom and sliced. Zero cuts mark a fixed image. The runtime ignores missing optional parts. If a texture’s actual dimensions disagree with the row, `style` returns null.

## Unity authoring and hot switching

Keep a single Complete JSON under Assets and its ui_themes sibling. Run **Tools → Small Hours → Set up Complete UI sprites**. The tool validates source sizes before batch editing, keeps the original canvases, applies Clamp, Bilinear and Full Rect, and saves a SmallHours_ThemeDatabase asset beside the spec. Use the Free menu for a TXT and adjacent ui_kit. The free project’s TXT lives in its UI pack, so copy it beside the Unity art directory during setup.

Create one Binding per Image. Use `button_gold_normal` on an Image with a Button to configure the other three states. For a tooltip use `tooltip`. A plain Image binding swaps the sprite and image type. A fixed portrait still needs Preserve Aspect in the Inspector. Wire a button to ApplyTheme with a string argument or call the method directly.

```csharp
using SmallHours.StarterKit;
using UnityEngine;

public sealed class SeasonPicker : MonoBehaviour
{
    public SmallHours_ThemeApplier target;
    public void Spring() => target.ApplyTheme("EmeraldGrove");
    public void Night() => target.ApplyTheme("MoonlitArcane");
    public void Autumn() => target.ApplyTheme("LanternWalnut");
}
```

## Responsive layout and small fills

Use a 1920 × 1080 reference canvas for these examples. Godot’s viewport stretch scales the whole frame. For game HUDs that reflow at ultrawide ratios, anchor a MarginContainer to the safe bounds and use size flags to distribute extra space. In Unity choose Canvas Scaler → Scale With Screen Size and start at a 0.5 width/height match. Test both 1280 × 720 and a tall window. Keep sprite pixels per unit consistent with Canvas reference pixels per unit.

A bar frame is 310 × 30. Inset each side by 6 to obtain 298 × 18. At 1% health, the visible fill is about 3 px, smaller than two 10 px cuts. Render the fill at a safe width and clip it from the left using a parent Control with clip_contents. Hide it at zero. Center the endcap at the visible edge. A slider has an 18 px track with an 8 px inner strip and 5 px vertical inset. A custom Godot HSlider rail needs positive minimum height even when its texture margins are present.

## Source-pixel reference

The starter rows come from the [original TXT](../packs/ui_lantern_parchment_free/UI_9Slice_Specs.txt). The additional rows document the Complete version-one layout. All three skins share these measurements. Entries with four zeroes stay fixed. The reference lists source dimensions, independent of the output canvas.

### Starter and Complete · 46 shared pieces

| PNG | Width × height | L | T | R | B |
| --- | ---: | ---: | ---: | ---: | ---: |
| parchment_window.png | 480 × 352 | 44 | 44 | 44 | 44 |
| quest_tracker.png | 472 × 346 | 44 | 44 | 44 | 44 |
| dialogue_box.png | 1320 × 246 | 44 | 44 | 44 | 44 |
| inventory_panel.png | 448 × 482 | 44 | 44 | 44 | 44 |
| hud_panel.png | 552 × 220 | 44 | 44 | 44 | 44 |
| tooltip.png | 324 × 292 | 44 | 44 | 44 | 44 |
| walnut_header.png | 448 × 76 | 32 | 32 | 32 | 32 |
| speaker_nameplate.png | 336 × 58 | 35 | 14 | 35 | 14 |
| tab_active.png | 160 × 52 | 19 | 14 | 19 | 14 |
| tab_inactive.png | 160 × 52 | 19 | 14 | 19 | 14 |
| tab_bar.png | 352 × 60 | 19 | 14 | 19 | 14 |
| button_gold_normal.png | 240 × 58 | 19 | 14 | 19 | 14 |
| button_gold_hover.png | 240 × 58 | 19 | 14 | 19 | 14 |
| button_gold_pressed.png | 240 × 58 | 19 | 14 | 19 | 14 |
| button_gold_disabled.png | 240 × 58 | 19 | 14 | 19 | 14 |
| button_stone_normal.png | 240 × 58 | 19 | 14 | 19 | 14 |
| button_stone_hover.png | 240 × 58 | 19 | 14 | 19 | 14 |
| button_stone_pressed.png | 240 × 58 | 19 | 14 | 19 | 14 |
| button_stone_disabled.png | 240 × 58 | 19 | 14 | 19 | 14 |
| slot_normal.png | 88 × 88 | 22 | 22 | 22 | 22 |
| slot_hover.png | 88 × 88 | 22 | 22 | 22 | 22 |
| slot_selected.png | 88 × 88 | 22 | 22 | 22 | 22 |
| slot_rarity_gold.png | 88 × 88 | 22 | 22 | 22 | 22 |
| slot_rarity_arcane.png | 88 × 88 | 22 | 22 | 22 | 22 |
| portrait_frame.png | 224 × 224 | 0 | 0 | 0 | 0 |
| leaf_divider.png | 228 × 36 | 0 | 0 | 0 | 0 |
| parchment_divider.png | 224 × 40 | 0 | 0 | 0 | 0 |
| bar_empty.png | 310 × 30 | 16 | 7 | 16 | 7 |
| bar_hp_fill.png | 298 × 18 | 10 | 5 | 10 | 5 |
| bar_hp_endcap.png | 34 × 34 | 0 | 0 | 0 | 0 |
| mark_hp.png | 44 × 44 | 0 | 0 | 0 | 0 |
| bar_mp_fill.png | 298 × 18 | 10 | 5 | 10 | 5 |
| bar_mp_endcap.png | 34 × 34 | 0 | 0 | 0 | 0 |
| mark_mp.png | 44 × 44 | 0 | 0 | 0 | 0 |
| bar_xp_fill.png | 298 × 18 | 10 | 5 | 10 | 5 |
| bar_xp_endcap.png | 34 × 34 | 0 | 0 | 0 | 0 |
| mark_xp.png | 44 × 44 | 0 | 0 | 0 | 0 |
| checkbox_off.png | 40 × 40 | 0 | 0 | 0 | 0 |
| toggle_off.png | 84 × 44 | 0 | 0 | 0 | 0 |
| checkbox_on.png | 40 × 40 | 0 | 0 | 0 | 0 |
| toggle_on.png | 84 × 44 | 0 | 0 | 0 | 0 |
| slider_track.png | 240 × 18 | 10 | 6 | 10 | 6 |
| slider_fill.png | 168 × 8 | 4 | 3 | 4 | 3 |
| slider_thumb.png | 40 × 40 | 0 | 0 | 0 | 0 |
| close.png | 48 × 48 | 0 | 0 | 0 | 0 |
| back.png | 48 × 48 | 0 | 0 | 0 | 0 |

### Complete · 51 additional pieces

| PNG | Width × height | L | T | R | B |
| --- | ---: | ---: | ---: | ---: | ---: |
| merchant_ledger.png | 612 × 492 | 44 | 44 | 44 | 44 |
| workbench.png | 542 × 428 | 44 | 44 | 44 | 44 |
| skill_canvas.png | 760 × 516 | 44 | 44 | 44 | 44 |
| paperdoll.png | 482 × 604 | 44 | 44 | 44 | 44 |
| settings_modal.png | 630 × 532 | 44 | 44 | 44 | 44 |
| save_card.png | 454 × 122 | 44 | 44 | 44 | 44 |
| title_frame.png | 544 × 624 | 44 | 44 | 44 | 44 |
| item_normal.png | 390 × 72 | 19 | 14 | 19 | 14 |
| item_hover.png | 390 × 72 | 19 | 14 | 19 | 14 |
| item_selected.png | 390 × 72 | 19 | 14 | 19 | 14 |
| recipe_card.png | 390 × 84 | 19 | 14 | 19 | 14 |
| coin_purse.png | 158 × 56 | 19 | 14 | 19 | 14 |
| stepper.png | 158 × 54 | 19 | 14 | 19 | 14 |
| dropdown.png | 390 × 52 | 19 | 14 | 19 | 14 |
| keybind.png | 112 × 46 | 19 | 14 | 19 | 14 |
| toast.png | 390 × 68 | 35 | 14 | 35 | 14 |
| menu_button.png | 390 × 70 | 35 | 14 | 35 | 14 |
| minus.png | 54 × 54 | 0 | 0 | 0 | 0 |
| plus.png | 54 × 54 | 0 | 0 | 0 | 0 |
| zoom_in.png | 54 × 54 | 0 | 0 | 0 | 0 |
| zoom_out.png | 54 × 54 | 0 | 0 | 0 | 0 |
| radio_off.png | 42 × 42 | 0 | 0 | 0 | 0 |
| radio_on.png | 42 × 42 | 0 | 0 | 0 | 0 |
| stat_divider.png | 320 × 16 | 16 | 5 | 16 | 5 |
| ledger_seam.png | 320 × 16 | 16 | 5 | 16 | 5 |
| skill_circle_locked.png | 128 × 128 | 0 | 0 | 0 | 0 |
| skill_circle_unlocked.png | 128 × 128 | 0 | 0 | 0 | 0 |
| skill_circle_active.png | 128 × 128 | 0 | 0 | 0 | 0 |
| skill_circle_maxed.png | 128 × 128 | 0 | 0 | 0 | 0 |
| skill_hex_locked.png | 128 × 128 | 0 | 0 | 0 | 0 |
| skill_hex_unlocked.png | 128 × 128 | 0 | 0 | 0 | 0 |
| skill_hex_active.png | 128 × 128 | 0 | 0 | 0 | 0 |
| skill_hex_maxed.png | 128 × 128 | 0 | 0 | 0 | 0 |
| result_socket.png | 128 × 128 | 0 | 0 | 0 | 0 |
| ingredient_trio.png | 336 × 128 | 0 | 0 | 0 | 0 |
| beam_dim.png | 220 × 32 | 5 | 5 | 5 | 5 |
| beam_lit.png | 220 × 32 | 5 | 5 | 5 | 5 |
| gear_helm.png | 96 × 96 | 0 | 0 | 0 | 0 |
| gear_weapon.png | 96 × 96 | 0 | 0 | 0 | 0 |
| gear_shield.png | 96 × 96 | 0 | 0 | 0 | 0 |
| gear_armor.png | 96 × 96 | 0 | 0 | 0 | 0 |
| gear_ring.png | 96 × 96 | 0 | 0 | 0 | 0 |
| gear_boots.png | 96 × 96 | 0 | 0 | 0 | 0 |
| brew_track.png | 480 × 30 | 14 | 6 | 14 | 6 |
| brew_fill.png | 480 × 20 | 14 | 6 | 14 | 6 |
| boss_fill.png | 480 × 20 | 14 | 6 | 14 | 6 |
| phase_tick.png | 36 × 54 | 0 | 0 | 0 | 0 |
| boss_banner.png | 840 × 108 | 178 | 44 | 178 | 44 |
| compass_frame.png | 520 × 520 | 0 | 0 | 0 | 0 |
| crest_divider.png | 520 × 88 | 0 | 0 | 0 | 0 |
| level_ribbon.png | 520 × 102 | 113 | 22 | 113 | 38 |

[Contents](00-HANDBOOK-INDEX.md) · [Next chapter](03-ICONS-SPRITES-AND-2D-ART-PIPELINE.md)
