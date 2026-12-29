# 00 · Small Hours developer handbook

**Version 2.3.0 · Godot 4.7+ · Unity 6 URP**
Start with the engine you use. Both paths begin with the same artwork and file IDs. The Godot project opens at the repository root. The Unity distribution is a directory of scripts to add to your own URP project.

## Quick index · 快速索引

| Chapter | Use it when… | 中文速查 |
| --- | --- | --- |
| 00 · First run | You want a working screen in five minutes | 首次运行与验收 |
| [01 · Architecture and packs](01-ARCHITECTURE-AND-DROP-IN-PACKS.md) | You have a folder of GLBs or an expansion ZIP | 资源目录、清单字段、免费版升级 |
| [02 · UI and themes](02-2D-UI-NINE-SLICE-AND-THEMING.md) | A corner stretches or you need to switch skins | 九宫格像素表、主题切换 |
| [03 · Icons and sprites](03-ICONS-SPRITES-AND-2D-ART-PIPELINE.md) | You have 600 icons, a walk cycle or a portrait | 图标检索、图集切片、头像和视差 |
| [04 · Models and rigs](04-3D-PBR-RIGGING-AND-ANIMATION.md) | You need the right channels, bones or clip names | 材质通道、骨骼重定向、机关动画 |
| [05 · Music and effects](05-AUDIO-ADAPTIVE-MUSIC-AND-SFX.md) | You want a combat transition without a volume dip | 等功率淡化、音效池、响度 |
| [06 · API](06-API-REFERENCE.md) | You need a signature, signal or return value | 函数、信号、返回值和示例 |
| [07 · Troubleshooting](07-TROUBLESHOOTING-AND-FAQ.md) | You hit an import problem or need the license boundary | 导入故障、商用授权和制作说明 |

## Compatible Asset Packs & Storefronts / 配套扩展素材与商店

Browse [360° previews in the Brand Hub](https://small-hours-assets.vercel.app/) or try the [free library](https://small-hours-assets.vercel.app/free). The [pack guide](01-ARCHITECTURE-AND-DROP-IN-PACKS.md) shows where to put each download.

[itch.io · 2D, 3D & audio](https://yaotao3000.itch.io/) · [Fab · Modular 3D & UI](https://www.fab.com/sellers/Small%20Hours) · [CGTrader · FBX & 3D](https://www.cgtrader.com/designers/jamesyao64) · [Fantasy RPG v3.0 Complete Studio Bundle](https://itch.io/s/249201/small-hours-fantasy-rpg-v30-complete-studio-bundle)

## Five minutes in Godot

1. Open [project.godot](../project.godot) in Godot 4.7+ with Forward+. Wait for the first GLB and texture import. The editor builds a global class list during this pass.
2. Press **F5**. The icon library shows 32 IDs. Enter `gold coin`, select the pouch and toggle the background. Clear the field to restore the page.
3. Open **UI themes**, drag Width and Height in opposite directions, then switch to Tooltip. Its corner cuts should stay at 44 source pixels. Open **Pack diagnostics**. A clean starter shows four model packs and one UI pack.
4. Open **Tavern**. Drink the selected ruby vial and watch HP rise from 62 to 92. Accept Bram’s letter, then click the middle journal row. Gold rises from 128 to 152 and an HP vial returns to the bag. Rechecking the objective cannot pay twice.
5. Open **3D stage**, play Cleaver Slash and switch to the slime. In **Trap vault** press T twice to fire and reset. The espresso machine is static and has its own camera.
6. Click [07 · Fjordhold 3D](../examples/godot4/07_3d_dual_season_modular_showcase/). Press M to swap finishes, G to extend the pier, L to change distance and C to walk.

Each tab creates a new example. Leaving a tab discards that example’s session. To retain game state in your own project, keep the inventory in an autoload or scene owner that outlives the view. For a standalone run, open a numbered scene in [examples/godot4](../examples/godot4/) and press **F6**. The [original tavern](../hearth.tscn) is also available at full design resolution.

### Your first control

Attach this script to an empty Control and run the scene. It builds a complete slot from the two starter folders. The slot owns the layout, the atlas owns the lookup, and the texture resource is shared.

```gdscript
extends Control

var icons := SmallHoursIconAtlas.new()
var skins := SmallHoursThemeEngine.new()

func _ready() -> void:
    skins.apply_theme_to_tree(self, "lantern_walnut")
    var slot := icons.build_rarity_slot("sword", "gold")
    add_child(slot)
    slot.position = Vector2(24, 24)
```

### Run the checks

From the project root on a Mac with a graphical login and Metal support, use the commands below. Import before running scripts from a clean checkout. The live test writes the icon browser, stage and diagnostics images in `previews/` and additional review images in Godot’s user data directory. Set SMALL_HOURS_REVIEW_DIR to direct the latter to a scratch volume.

```sh
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
"$GODOT" --headless --import --quit
"$GODOT" --rendering-driver metal --script verification/run_sdk_tests.gd
python verification/package_adapters.py
python verification/check_sdk.py
```

The Metal assertion intentionally fails on another driver. To run the examples on a different GPU, use F5. Inspect the engine output as well as the test total. An engine diagnostic can be independent of the assertion count.

## Five minutes in Unity 6

1. Open a URP project with uGUI installed. Copy [sdk/unity6](../sdk/unity6/) to `Assets/SmallHours` and [the example](../examples/unity6/SmallHours_QuickstartExample.cs) to `Assets/Examples`. Preserve the Editor directory so UnityEditor references stay out of players. Remove v1 copies first.
2. Copy [ui_kit](../ui_kit/), [the TXT spec](../packs/ui_lantern_parchment_free/UI_9Slice_Specs.txt) and [icons_64x64](../icons_64x64/) next to each other under `Assets/Art`. Wait for Unity to finish importing.
3. Run **Tools → Small Hours → Set up Free UI sprites**. Select the icons folder in Project and run **Tools → Small Hours → Batch Import Icons & Build Catalog**. The database sits beside the spec. The catalog sits in the selected directory.
4. Create a Canvas with an Image for the potion, a separate Image for a button and a legacy uGUI Text for the counters. Add SmallHours_ThemeApplier to the Canvas, assign the database, and add a binding from the button’s Image to `button_gold_normal`. Add a Button component on that Image for sprite swapping.
5. Add SmallHours_QuickstartExample to a GameObject. Unity adds the inventory. Assign skin, icons, potion and status. Wire Button.onClick to Drink. Enter Play mode. HP rises on click. Add another button pointing to SaveGame and re-enter Play mode to verify persistence.

A rig, music and effects are optional. To enable the training button, set up the Animator paths in [chapter 04](04-3D-PBR-RIGGING-AND-ANIMATION.md). The quickstart uses Unity’s JSON save format. The two engines share pack manifests, while saves remain engine-specific.

**中文上手**　用 Godot 4.7+ 打开仓库根目录的项目，等待资源导入结束，再按 F5。初始页面有 32 个图标。点 **07 · Fjordhold 3D**，按 M 换季、G 拼接码头、L 切换距离、C 步行查看。点击右上角查看五个免费资源包。把扩展包解压到 `packs/` 的独立子目录，等待导入后重新运行。Unity 用户只需复制对应脚本和自己的素材，保留 Editor 子目录，再执行上面的两个菜单命令。付费内容不随本仓库分发。

[Back to overview](../README.md) · [Next chapter](01-ARCHITECTURE-AND-DROP-IN-PACKS.md)
