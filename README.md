# Small Hours SDK · [v3.4.0](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/tag/v3.4.0)

## Play 16 browser demos in Godot 4.7 WebGL

Start with either 3D scene in a WebGL 2 browser. Drag to orbit and scroll or pinch to zoom.

| Interactive world | Try it in the browser | Files and sample terms |
| --- | --- | --- |
| [**Living Kingdom**](https://small-hours-assets.vercel.app/play/cozy-rpg-universe/) | Press `1`–`4` to swap the active 256 × 256 palette across four seasons. Press `L` to change the light. | [Cozy RPG Universe](https://small-hours-assets.vercel.app/cozy-rpg-universe) |
| [**Night Shift**](https://small-hours-assets.vercel.app/play/psx-nightshift/) | Press `V` to compare smooth rendering with 1996 vertex snapping and 5-bit dithering. Press `R` to switch between rain and fog. | [Night Shift Universe](https://small-hours-assets.vercel.app/night-shift-universe) |

| Combat & quests | Life sims & crafting | Shaders, UI, rhythm & AI |
| --- | --- | --- |
| [**Roguelike Deckbuilder v2.0**](https://small-hours-assets.vercel.app/play/deckbuilder/) | [Cozy Alchemy](https://small-hours-assets.vercel.app/play/cozy-alchemy/) | [Retro 1996](https://small-hours-assets.vercel.app/play/retro-1996/) |
| [Cozy Tactics](https://small-hours-assets.vercel.app/play/cozy-tactics/) | [Cozy Cooking](https://small-hours-assets.vercel.app/play/cozy-cooking/) | [Cozy Shop UI](https://small-hours-assets.vercel.app/play/cozy-shop-ui/) |
| [Cozy Survivors](https://small-hours-assets.vercel.app/play/cozy-survivors/) | [Cozy Farming](https://small-hours-assets.vercel.app/play/cozy-farming/) | [Cozy Rhythm · Beat Kitchen](https://small-hours-assets.vercel.app/play/cozy-rhythm/) |
| [Cozy Tower Defense](https://small-hours-assets.vercel.app/play/cozy-tower-defense/) | [Cozy Fishing](https://small-hours-assets.vercel.app/play/cozy-fishing/) | [Cozy Shopkeeper](https://small-hours-assets.vercel.app/play/cozy-shopkeeper/) |
| [Cozy Dialogue](https://small-hours-assets.vercel.app/play/cozy-dialogue/) | [Cozy Pet Companion](https://small-hours-assets.vercel.app/play/cozy-pet/) | [Browse the arcade →](https://small-hours-assets.vercel.app/play/) |

The browser loads each demo on demand. The two 3D collections have separate licenses and evaluation samples. For editable SDK code, [download 12 MIT starters](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/download/v3.4.0/SmallHours_SDK_v3.4.0_12InstantDemos_MIT.zip) or [browse the Unity and Godot projects](samples/).

**Roguelike Deckbuilder v2.0** · **40 Cards · 14 Enemies · 20 Relics**<br>
Try the **Live In-Game Cost Editor** and **Same-Seed Replay** together. In **Compendium**, lower Kingsbane’s cost twice. Replay seed `741`, then play Sunsteel and Kingsbane to defeat the Bell Moth in one turn.

**Cozy Curve World Trilogy** · **Blender 4.5 N-Panel**<br>
The **Street** and **Harbor** generators each offer eight presets. Bend a Bézier curve to turn a row of shops around a corner or wrap a boardwalk around a cove. Export static FBX and GLB meshes while keeping the curve editable in Blender.

| [Play the opening hand](https://small-hours-assets.vercel.app/play/deckbuilder/) | Street generator | Harbor generator |
| --- | --- | --- |
| [![Seed 741 against the Bell Moth, with Sunsteel and Kingsbane in hand](docs/media/deckbuilder-v2.jpg)](https://small-hours-assets.vercel.app/play/deckbuilder/) | ![A curved cobblestone street lined with shops and cherry trees](docs/media/cozy-curve-street.png) | ![A curved fishing wharf with piers, striped stalls and a lighthouse](docs/media/cozy-curve-harbor.png) |

The MIT bundle contains 12 standalone starters. For the card effect, open [sample 03](samples/03_card_foil_tilt_shader_starter/). The full Deckbuilder source and Blender add-ons are separate.

## Run the 12 MIT starters locally

Each starter has two independent projects, one for **Godot 4.7.1** and one for **Unity 6 URP (6000.3.30f1)**. Pick a folder in [`samples/`](samples/) and open just the engine you need.

- **Godot** — Import `godot/project.godot` and press **F5**. To launch the foil card directly, run the command below from the repository or extracted bundle root.
- **Unity** — Add the sample’s `unity/` folder to Unity Hub. After packages resolve, choose the [sample’s Play command](samples/README.md) under **Tools → Small Hours**.

```sh
godot --path samples/03_card_foil_tilt_shader_starter/godot
```

| [MIT starter](samples/LICENSE) | What you can edit | Related browser demo |
| --- | --- | --- |
| [01 · Retro 1996](samples/01_retro_1996_shader_starter/) | Screen-space vertex snap and 4×4 Bayer dither on a rotating lighthouse | [Retro 1996](https://small-hours-assets.vercel.app/play/retro-1996/) · Pause the camera and compare Snap 0 with 160. |
| [02 · Cozy HUD & parchment dialogue](samples/02_cozy_ui_toolkit_starter/) | Three hearts, a gold counter and a three-page conversation with Pip | [Cozy Dialogue](https://small-hours-assets.vercel.app/play/cozy-dialogue/) · Give Pip mint or a pearl and compare endings. [Try the shop UI](https://small-hours-assets.vercel.app/play/cozy-shop-ui/) to test quest rewards. |
| [03 · Holographic card foil](samples/03_card_foil_tilt_shader_starter/) | A 3D card, a damped spring and an angle-sensitive rainbow sheen | [Roguelike Deckbuilder v2.0](https://small-hours-assets.vercel.app/play/deckbuilder/) · Change a card cost and replay the same seed. |
| [04 · Day, night & weather](samples/04_day_night_weather_clock_starter/) | A 24-hour valley lighting cycle, window lights, rain and petals | [Cozy Farming](https://small-hours-assets.vercel.app/play/cozy-farming/) · Water a strawberry, sleep and harvest it. |
| [05 · Bitmask road autotiler](samples/05_bitmask_road_autotiler_starter/) | A paintable road map with all 16 cardinal connections | Local starter only |
| [06 · Shopkeeper haggling](samples/06_shopkeeper_haggling_starter/) | Live −10% to +25% bakery counter slider, 3 reactive cat expressions & Gold payout | [Cozy Shopkeeper](https://small-hours-assets.vercel.app/play/cozy-shopkeeper/) · Ask Pip for 25% more on a berry tart. |
| [07 · Fishing tension reel](samples/07_fishing_tension_reel_starter/) | Timed `!` strike, damped spring tension bar & Sakura Trout catch card | [Cozy Fishing](https://small-hours-assets.vercel.app/play/cozy-fishing/) · Hold and release to reel in a trout. |
| [08 · Tactical grid knockback](samples/08_tactical_grid_knockback_starter/) | A* 4-step range on a 5×5 courtyard, Shield Bash `-6 HP / BUMP +1` & 1-click Undo | [Cozy Tactics](https://small-hours-assets.vercel.app/play/cozy-tactics/) · Bash a slime into a powder keg, then undo the chain. |
| [09 · Cozy Alchemy cauldron](samples/09_cozy_alchemy_cauldron_starter/) | 3-ingredient crush bar, heat toggle, circular stir color blend & Meadow Heart Masterwork | [Cozy Alchemy](https://small-hours-assets.vercel.app/play/cozy-alchemy/) · Bottle Meadow Heart near 45 degrees. |
| [10 · Cozy Cooking bistro](samples/10_cozy_cooking_kitchen_starter/) | Chop → Pan sizzle sweet-spot → Serve Honey Toast with combo tips & 1-click Reset | [Cozy Cooking](https://small-hours-assets.vercel.app/play/cozy-cooking/) · Keep the pan in the green to make Honey Toast. |
| [11 · Cozy Pet companion](samples/11_cozy_pet_companion_starter/) | Feed, brush & toss ball with Mochi to hit 100 Heart Bond XP & unlock her sun hat | [Cozy Pet Companion](https://small-hours-assets.vercel.app/play/cozy-pet/) · Feed, brush and play fetch to earn Mochi’s sun hat. |
| [12 · Cozy Rhythm beat-clock](samples/12_cozy_rhythm_beat_starter/) | 4-lane 108 BPM chart with `±150 ms` latency calibration, ×4 Fever & Rank screen | [Beat Kitchen](https://small-hours-assets.vercel.app/play/cozy-rhythm/) · Start with Space, then hit D, F, J and K in time. |

<details>
<summary>Compare all 12 starters in Unity and Godot</summary>

![Mochi the calico cat and the fox bard rhythm beat-clock running live in Unity 6 URP and Godot 4.7](docs/assets/v33_2samples_grid.png)

![Cozy Alchemy Cauldron and Cozy Cooking Bistro running live in Unity 6 URP and Godot 4.7](docs/assets/v32_2samples_grid.png)

![Pip buys a honey loaf, a fishing line settles into the green zone, and a knight lines up a Shield Bash](docs/assets/v31_3samples_grid.png)

![The retro lighthouse, Pip’s dialogue, a foil moon card, a lakeside weather clock and painted roads](docs/assets/v3_5samples_grid.png)

</details>

![Retro lighthouse at sunset. Small Hours RPG Starter Kit for Unity 6 URP and Godot 4.7](docs/assets/v3_showcase_banner.png)

[itch.io](https://yaotao3000.itch.io/) · [CGTrader (3D Environments & Free Hero Props)](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord Community](https://discord.gg/qF94qQgMEW)

---

## Live Dual-Mood 3D & Modular Grid Snap (`v2.4.x` Showcase)

[![Godot 4.7.2 Metal capture of the Fjordhold longship changing from autumn to winter as two 4 m pier bays snap into place](previews/sdk-3d-mood-swap-live.gif)](examples/godot4/07_3d_dual_season_modular_showcase/)

```sh
git clone https://github.com/yaotao3000/small-hours-rpg-starter-kit.git
cd small-hours-rpg-starter-kit
```

Open [project.godot](project.godot) in **Godot 4.7+ Forward+**. Once the first import finishes, press **F5** and click **07 · Fjordhold 3D**. The ten-second tour starts here. Press **M** to turn the red sail blue, then **G** to extend the pier by 4 m. **L** compares three real mesh levels. **C** puts you on the pier with WASD and arrow keys.

[Autumn · 1080p](previews/sdk-3d-autumn.jpg) · [Winter · 1080p](previews/sdk-3d-winter.jpg) · [Browse the ship in 3D](https://small-hours-assets.vercel.app/fjordhold) · [Free Fjordhold starter](https://www.fab.com/listings/bb0f8a5e-dc4f-436f-ae4e-ea66a802ce4f) · [Complete kit](https://www.fab.com/listings/f0c04ff1-e26b-4dea-91df-ff860915a70a)

## New in v2.4.1 · Free MIT 2D Wind Foliage & Pixel Water Shaders (Godot 4 & Unity 6 URP)

Zero-dependency 2D shaders to bring static pixel trees, grass, and ponds to life (`examples/cozy_2d_shaders/`, MIT licensed, verified in Godot 4.7.1 & Unity 6 URP):
- **Godot 4**: [`cozy_2d_wind_foliage.gdshader`](examples/cozy_2d_shaders/godot4/cozy_2d_wind_foliage.gdshader) · [`cozy_2d_pixel_water.gdshader`](examples/cozy_2d_shaders/godot4/cozy_2d_pixel_water.gdshader) · [`pond_preview.tscn`](examples/cozy_2d_shaders/godot4/pond_preview.tscn)
- **Unity 6 URP**: [`Cozy2DWindFoliage.shader`](examples/cozy_2d_shaders/unity6_urp/Cozy2DWindFoliage.shader) · [`Cozy2DPixelWater.shader`](examples/cozy_2d_shaders/unity6_urp/Cozy2DPixelWater.shader)
- [Read the full 2D Shader guide](examples/cozy_2d_shaders/README.md) · [Direct ZIP download](downloads/SmallHours_Cozy2D_MIT_Shaders_v2.4.1.zip) · [2D Cozy Pixel Packs on itch.io](https://yaotao3000.itch.io/)

## New in v2.4.0 · Free MIT PSX 1996 Retro Shader (Godot 4 & Unity 6 URP)

Drop-in opaque 3D retro shader with three independent toggles (**`V`** Vertex Snap · **`A`** Affine UV Warping · **`D`** 4×4 Bayer Dither), verified in Godot 4.7.1 Metal Forward+ and Unity 6 URP (`0` errors/warnings, MIT licensed).

| Modern PBR (all off) | PSX 1996 (all on) |
| --- | --- |
| [![Modern PBR lighthouse and perspective-correct pier](examples/psx1996/comparison/before.png)](examples/psx1996/README.md) | [![PSX 1996 snapped lighthouse with affine pier markings and Bayer dither](examples/psx1996/comparison/after.png)](examples/psx1996/README.md) |

- [Read the full PSX 1996 guide & shader code](examples/psx1996/README.md) · [Godot 4 `.gdshader`](examples/psx1996/godot4/psx1996_retro.gdshader) · [Unity 6 URP `.shader`](examples/psx1996/unity6/SmallHours_PSX1996_URP.shader) · [Direct ZIP download](downloads/SmallHours_PSX1996_MIT_Shader_v2.4.0.zip)
- Pair with our free PSX & 2D starters on itch.io: [Lighthouse Point 1996 Free Starter](https://yaotao3000.itch.io/lighthouse-point-1996-free-starter) · [Hearth & Crypt 2D Free Starter](https://yaotao3000.itch.io/hearth-and-crypt-free-starter)

## Instant 3D Showcase & Zero-GC Code Edition

| Godot 4.7+ | Unity 6 URP | Blender 4.x |
| --- | --- | --- |
| [Run the harbor](examples/godot4/07_3d_dual_season_modular_showcase/showcase.tscn) | [Run the shop](examples/unity6/ZeroGCShopLoop/) | [Run the STL checker](tools/3d-pipeline/blender_stl_watertight_checker.py) |
| Press F6 in the scene. Compare 64,256 triangles at LOD0 with 6,192 at LOD2 on the first bay. | Attach `ZeroGCAllocationProbe` to an empty GameObject and press Play. Inspect 217 sales, 217 rejections and 1,083 gold alongside thread allocations. | Select a mesh in Object Mode and run the script. Check open edges, winding, bed contact and signed volume. A folder works too. |
| [Godot add-on](addons/small_hours_sdk/) | [Unity adapter](sdk/unity6/) | [Batch instructions](tools/3d-pipeline/) |

## Free Browser Dev Tools (Zero Install, 100% Local)

Your files stay on your device.

| Tool | What it does |
| --- | --- |
| [PBR ORM / ARM / Unity Mask Map Channel Packer](https://small-hours-assets.vercel.app/tools/orm-channel-packer) | Pack texture channels into a lossless PNG for Unreal Engine 5, Godot 4 or Unity 6. |
| [28mm / 32mm Tabletop Scale & Grid Calculator](https://small-hours-assets.vercel.app/tools/tabletop-scale-calculator) | Get the scale percentage for your resin or FDM slicer and count tiles and walls for Kill Team or other wargaming tables. |
| [Pixel Sprite Sheet Slicer & Live Animator](https://small-hours-assets.vercel.app/tools/sprite-sheet-animator) | Slice a PNG sheet, preview a loop and export Godot 4 SpriteFrames (`.tres`) or JSON. |
| [3D Texel Density & LOD Triangle Budget Calculator](https://small-hours-assets.vercel.app/tools/texel-density-calculator) | Calculate texel density, compare BC7 and ASTC VRAM usage, and plan LOD0–2 triangle budgets for UE5, Unity 6 and Godot 4. |

## Code → Free Level-1 Starter → Complete 125–144 Asset Kit

The harbor includes five designs from the Fjordhold starter. Each Fab environment below offers **12 free designs** and **132 in the complete kit**. The other environments are separate downloads.

| Code and live preview | Free Level-1 starter on Fab | Complete kit on Fab |
| --- | --- | --- |
| [07 · Fjordhold code](examples/godot4/07_3d_dual_season_modular_showcase/showcase.gd) · [Longship viewer](https://small-hours-assets.vercel.app/fjordhold) | [Fjordhold · 12 designs](https://www.fab.com/listings/bb0f8a5e-dc4f-436f-ae4e-ea66a802ce4f) | [Nordic Viking Village · 132](https://www.fab.com/listings/f0c04ff1-e26b-4dea-91df-ff860915a70a) |
| [Blender mood swap](tools/3d-pipeline/blender_dual_mood_swapper.py) · [Aegean viewer](https://small-hours-assets.vercel.app/aegean) | [Aegean · 12 designs](https://www.fab.com/listings/d206a08d-8864-47ee-b35a-248da798faff) | [Cliffside Villa & Harbor · 132](https://www.fab.com/listings/33502365-75a7-4f1f-8b3a-1e7fad064286) |
| [Distance LOD](addons/small_hours_sdk/) · [Xibalba viewer](https://small-hours-assets.vercel.app/xibalba) | [Xibalba · 12 designs](https://www.fab.com/listings/762a1053-b755-4a40-a031-fe8e23b0150b) | [Overgrown Jungle Temple · 132](https://www.fab.com/listings/c7e5e674-4763-48a1-a288-e5e5eee78a2b) |

[Brand Hub](https://small-hours-assets.vercel.app/) · [Discord Community](https://discord.gg/qF94qQgMEW) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [CGTrader tabletop sets](https://www.cgtrader.com/jamesyao64) · [DEV.to engineering notes](https://dev.to/yaotao3000/how-we-built-dual-season-modular-3d-environments-autumn-winter-with-2k-orm-textures-3-lods--280a)

<p align="center">
<a href="https://www.fab.com/listings/f0c04ff1-e26b-4dea-91df-ff860915a70a"><img src="docs/media/fab-viking-fjordhold.jpg" width="25%" alt="Fjordhold longship at the timber village quay"></a><a href="https://www.fab.com/listings/33502365-75a7-4f1f-8b3a-1e7fad064286"><img src="docs/media/fab-aegean-santorini.jpg" width="25%" alt="Whitewashed Aegean villas above a blue harbor"></a><a href="https://www.fab.com/listings/c7e5e674-4763-48a1-a288-e5e5eee78a2b"><img src="docs/media/fab-xibalba-temple.jpg" width="25%" alt="Xibalba step pyramid in the jungle"></a><a href="https://small-hours-assets.vercel.app/shoguns-pagoda-stl"><img src="docs/media/cgtrader-tabletop-stl.jpg" width="25%" alt="Samurai and oni tabletop miniature render"></a>
</p>

[Start in five minutes](docs/00-HANDBOOK-INDEX.md) · [Drop in a pack](docs/01-ARCHITECTURE-AND-DROP-IN-PACKS.md) · [API reference](docs/06-API-REFERENCE.md) · [中文速查](docs/00-HANDBOOK-INDEX.md) · [Live 360° Catalog](https://small-hours-assets.vercel.app/) · [itch.io Store](https://yaotao3000.itch.io/) · [Fab Store](https://www.fab.com/sellers/Small%20Hours)

| Storefront | Explore the collection | Featured projects |
| --- | --- | --- |
| [Small Hours on CGTrader](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) | Cozy shop interiors (2K PBR + LOD0–2) and printable tabletop worlds | [Free Hero 3D Props & Starters](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) |
| [Small Hours on itch.io](https://yaotao3000.itch.io/) | Dual-engine Unity 6 & Godot 4 frameworks, 2D RPG kits & PSX 3D packs | [Retro 1996 Shaders](https://yaotao3000.itch.io/retro-1996-cozy-shader-pro-suite) · [Cozy RPG UI](https://yaotao3000.itch.io/cozy-rpg-shop-ui-system) · [Deckbuilder · store edition](https://yaotao3000.itch.io/roguelike-deckbuilder-framework) |
| [Small Hours Brand Hub](https://small-hours-assets.vercel.app/) | Rotate 3D models and compare finishes in the browser | [Free library](https://small-hours-assets.vercel.app/free) |

## Engineering Guides & Live 3D Showcases

Rotate a starter model in your browser and switch between two finishes.

| Live 3D showcase | Model and finishes |
| --- | --- |
| [Fjordhold Viking Village](https://small-hours-assets.vercel.app/fjordhold) | Drakkar longship in autumn and winter |
| [Aegean Cliffside Villa](https://small-hours-assets.vercel.app/aegean) | Shuttered window in whitewash and weathered ochre |
| [Xibalba Jungle Temple](https://small-hours-assets.vercel.app/xibalba) | Jade altar in daylight and torchlight |

**Engineering guides on DEV.to**

- [Godot 4 and Blender · Keep autumn and winter materials in sync across three LODs](https://dev.to/yaotao3000/how-we-built-dual-season-modular-3d-environments-autumn-winter-with-2k-orm-textures-3-lods--280a)
- [Unity 6 URP · How we measured 0 B of managed allocations over 1,302 shop simulation steps](https://dev.to/yaotao3000/zero-gc-gameplay-loops-in-unity-6-urp-how-we-measured-0-b-over-1302-cozy-shop-simulation-steps-3n03)
- [Blender · Check 240 tabletop STLs for watertight meshes and plan a 28 mm test print](https://dev.to/yaotao3000/engineering-240-watertight-tabletop-stls-in-blender-manifold-checks-support-free-limits-and-a-28-2mid)

Explore [The Pharaoh’s Sunken Tomb & Obelisk](https://small-hours-assets.vercel.app/pharaohs-sunken-tomb-stl) or [browse the tabletop collection on CGTrader](https://www.cgtrader.com/designers/jamesyao64).

**Godot Asset Library** · [v2.2.0 submission record](docs/GODOT_ASSET_LIBRARY_SUBMISSION.md) · `#25666` was submitted for review separately. [Download the v2.3.0 add-on from GitHub](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/download/v2.3.0/small-hours-godot-addon-v2.3.0.zip).

## 3D pipeline tools

| Editor | First task |
| --- | --- |
| [Unreal Engine 5](tools/3d-pipeline/ue5_orm_material_validator.py) | Select textures and meshes. Check linear ORM masks, normal settings and reference dimensions before applying any fixes. |
| [Blender 4.x](tools/3d-pipeline/blender_stl_watertight_checker.py) | Check an active mesh or a folder of STL files. See [The Sunken Crypt](https://small-hours-assets.vercel.app/sunken-crypt-stl) for the four free terrain pieces and the 32-piece set. |
| [Blender 4.x / 5.x](tools/3d-pipeline/blender_dual_mood_swapper.py) | Select objects and run the script to switch Dry/Wet or Day/Night map pairs. Run again to reverse. |
| [Godot 4.7+](tools/3d-pipeline/godot4_lod_and_mood_switcher.gd) | Switch two PBR materials and configure native distance LOD and far culling. |

[Setup and conventions](tools/3d-pipeline/) · [Download the Godot add-on](downloads/small-hours-godot-addon-v2.3.0.zip) · [Try the RPG item counter](addons/small_hours_sdk/) · [Asset Library submission fields](docs/GODOT_ASSET_LIBRARY_SUBMISSION.md)

![The live Small Hours icon library showing 32 painted icons, five rarity frames, a portrait and nine atlas cells](previews/sdk-hub-icon-browser.jpg)

## Use your own packs

**Godot**　Open [project.godot](project.godot), wait for imports and press **F5**. Use the tabs to change scenes. Open [Pack diagnostics](previews/sdk-pack-diagnostics.jpg) to see installed packs, source counts and optional links to related assets. The original starter packs contain 46 UI textures, 32 icons, five GLBs and 15 model animations.

**Unity**　Copy [the Unity SDK](sdk/unity6/) into Assets in a Unity 6 URP project with uGUI. Keep its Editor folder. Follow the [two import menus and Inspector setup](docs/00-HANDBOOK-INDEX.md) and add the [quickstart component](examples/unity6/SmallHours_QuickstartExample.cs). Supply your imported models and Animator Controller.

## Seven live Godot examples

| Open with F6 | Try this |
| --- | --- |
| [01 · Lantern Inn](examples/godot4/01_cozy_rpg_hud_and_inventory/tavern.tscn) | Drink a vial, trade with Bram, accept the letter and collect the quest reward. |
| [02 · Nine-slice workshop](examples/godot4/02_nine_slice_theme_builder/theme_builder.tscn) | Resize a tooltip, compare four button states and inspect source margins. |
| [03 · Icon library](examples/godot4/03_icon_browser_and_rarity_slots/icon_browser.tscn) | Search by stem, compare walnut and parchment, then inspect a sliced portrait. |
| [04 · Character stage](examples/godot4/04_3d_character_and_boss_stage/stage.tscn) | Orbit Goblin Raider, trigger a slime hop, switch lighting and inspect wireframe. |
| [05 · Trap vault](examples/godot4/05_3d_interactive_trap_vault/vault.tscn) | Press C for the chest, S for spikes and T for both. Inspect the espresso machine independently. |
| [06 · Master hub](examples/godot4/06_master_sdk_hub/master_hub.tscn) | Jump between examples and inspect installed packs, source totals and module availability. |
| [07 · Fjordhold 3D](examples/godot4/07_3d_dual_season_modular_showcase/showcase.tscn) | Swap autumn and winter PBR surfaces, snap a 4 m pier bay, cycle distance LOD and walk the dock. |

![Goblin Raider running on the Small Hours three-point studio stage with six live animation controls](previews/sdk-3d-stage-live.jpg)

## What runs where

| Capability | Godot 4.7+ | Unity 6 URP |
| --- | --- | --- |
| Pack metadata | Manifest validation and recursive raw-folder scan | Serializable pack.json reader |
| UI themes | TXT and Complete JSON, cached styles and inherited Theme | Two editor import paths, database and uGUI sprite swaps |
| Icons | PNG/SVG, resolution fallback, search and rarity frames | PNG batch import and indexed Sprite catalog |
| Sheets and portraits | Grid slicing, sprite animation, masks and parallax | Use Sprite Editor and uGUI with the [art guide](docs/03-ICONS-SPRITES-AND-2D-ART-PIPELINE.md) |
| RPG state | Stackable items, six slots, signals, JSON saves and branching quests | Inventory, equipment, UnityEvents and JSON saves |
| 3D | Automatic bounds, ACES, semantic clips and trap states | Animator states, aliases and Trigger routing |
| Audio | Dual decks, pooled SFX and bus routing | Dual AudioSources, pooled SFX and mixer groups |

```text
  Free starter           Expansion folder           Your own art
        \                       |                       /
         +----------- pack.json or raw scan -----------+
                              |
           +------------------+------------------+
           |                                     |
   Godot registry + adapters          Unity import tools + metadata
           |                                     |
  2D controls / 3D / audio              uGUI / Animator / audio
           |                                     |
   Seven runnable scenes               Quickstart + shop loop
```

For a free-to-paid UI upgrade, extract the Complete JSON, ui_themes and optional icons into one new [packs](packs/) folder. Let Godot import and relaunch. Moonlit Arcane and Emerald Grove join Lantern Walnut without game code edits. Additional GLBs appear in the stage picker. Audio and paid products are optional and supplied separately.

## Compatible Drop-In Asset Packs & Bundles

| SDK subsystem | Compatible packs | What to try |
| --- | --- | --- |
| UI Themes | [Free Cozy Fantasy RPG UI Starter](https://yaotao3000.itch.io/free-cozy-fantasy-rpg-ui-godot-unity) · [Lantern & Parchment Complete](https://yaotao3000.itch.io/lantern-parchment-fantasy-rpg-ui) | Compare all three skins in the nine-slice workshop. |
| Icon Libraries | [256 Hand-Painted RPG Icons Mega Bundle](https://itch.io/s/237689/256-hand-painted-rpg-icons-mega-bundle-4-packs) · [itch.io icon library](https://yaotao3000.itch.io/) | Search by filename stem and test rarity frames. |
| 3D Heroes & Bosses | [4 Heroes & Bosses v3.0](https://yaotao3000.itch.io/animated-stylized-rpg-heroes-bosses-v2) · [Paladin & Lich v3.0](https://yaotao3000.itch.io/radiant-paladin-obsidian-lich-boss-v3) · [14-Hero Bestiary](https://yaotao3000.itch.io/small-hours-14-hero-3d-craft-collection-v2) | [Preview free models in 360°](https://small-hours-assets.vercel.app/free) or try [Slime King v2.0 on Fab](https://www.fab.com/listings/2cbcff29-e66c-4617-a485-0e88a83f8d38). |
| 3D Modular Tavern | [32-Piece Tavern & Alchemy Kit v2.1](https://yaotao3000.itch.io/cozy-fantasy-tavern-alchemy-diorama-v2) | Check scale on the stage before placing modules. |
| 3D Dungeon Traps | [Dungeon Traps & Relics v3.0](https://yaotao3000.itch.io/animated-dungeon-traps-relics-v3) | Inspect 16 clips across eight props. |
| Adaptive RPG Music | [Cozy Fantasy & RPG Game Music Vol. 1](https://yaotao3000.itch.io/cozy-fantasy-rpg-music-vol-1) | Assign exploration and encounter cues to the audio director. |
| Complete RPG Bundle | [Fantasy RPG v3.0 Complete Studio Bundle](https://itch.io/s/249201/small-hours-fantasy-rpg-v30-complete-studio-bundle) | [Preview the catalog](https://small-hours-assets.vercel.app/) and install each pack in its own folder. |

## SDK downloads and standalone v2.3.0 adapters

| Distribution | Get it | Contents |
| --- | --- | --- |
| Full SDK | [Download the latest release](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/latest) · [project entry](project.godot) | Select Source code (zip) for all seven examples, starter art and tools. |
| Godot add-on | [Installable ZIP](downloads/small-hours-godot-addon-v2.3.0.zip) · [Source and guide](addons/small_hours_sdk/) | Two nodes for PBR finishes, distance LOD and inventory counts. Enable Small Hours SDK under Project Settings → Plugins. |
| Godot adapter | [Download Godot ZIP](downloads/small-hours-godot4-v2.3.0.zip) · [Source](sdk/godot4/) · [examples](examples/godot4/) | Nine runtime scripts including the trap helper. Keep the starter art paths for the examples. |
| Unity adapter | [Download Unity ZIP](downloads/small-hours-unity6-v2.3.0.zip) · [Source](sdk/unity6/) · [example](examples/unity6/) | Two editor tools, seven runtime classes and both examples, including the shop probe. |
| 3D pipeline | [Download tools ZIP](downloads/small-hours-3d-pipeline-tools-v2.3.0.zip) · [Source](tools/3d-pipeline/) | Two Blender scripts, the UE5 ORM validator and the standalone Godot switcher. |
| Individual free starter archives | [Original v1.0.0 distribution](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/tag/v1.0.0) | Separate source art and engine packages for the original starters. |

Both adapter ZIPs include code, an installation README and the MIT license. Extract the Godot ZIP at the project root or the Unity ZIP inside Assets. Use the full checkout for the bundled artwork and runnable Godot scenes.

## Engineering handbook

| Get started | Build the presentation | Integrate and ship |
| --- | --- | --- |
| [00 · Quickstart / 中文](docs/00-HANDBOOK-INDEX.md) | [02 · 97 slice references](docs/02-2D-UI-NINE-SLICE-AND-THEMING.md) | [05 · Music and effects](docs/05-AUDIO-ADAPTIVE-MUSIC-AND-SFX.md) |
| [01 · Architecture and packs](docs/01-ARCHITECTURE-AND-DROP-IN-PACKS.md) | [03 · Icons and sprites](docs/03-ICONS-SPRITES-AND-2D-ART-PIPELINE.md) | [06 · API and signals](docs/06-API-REFERENCE.md) |
| [Original tavern scene](hearth.tscn) | [04 · PBR, rigs and traps](docs/04-3D-PBR-RIGGING-AND-ANIMATION.md) | [07 · Troubleshooting and FAQ](docs/07-TROUBLESHOOTING-AND-FAQ.md) |

## Verify the examples

Run these commands from the project root with Godot 4.7+ and Python 3.11 on your path.

```sh
godot --headless --audio-driver Dummy --import
godot --headless --audio-driver Dummy --script res://verification/test_addon.gd
godot --headless --audio-driver Dummy --script res://verification/test_example_07_3d_showcase.gd
python3 -m unittest discover -s verification -p 'test_*.py'
python3 verification/check_sdk.py
```

On Apple Silicon with Godot 4.7.2, the [full SDK suite](verification/run_sdk_tests.gd) uses Metal Forward+ and refreshes three preview images. For [Example 07](verification/test_example_07_3d_showcase.gd), running with a renderer also compares pixels across the finish swap and bay extension. The Unity probe includes its own sales assertions. Verify allocation behavior in your target player.

```sh
godot --embedded --debug --audio-driver Dummy --rendering-driver metal --script res://verification/test_example_07_3d_showcase.gd
godot --embedded --debug --audio-driver Dummy --rendering-driver metal --script res://verification/run_sdk_tests.gd
```

**Rights and production**　The [MIT license](sdk/LICENSE) covers code. The [starter asset license](LICENSE.txt) permits commercial games and excludes standalone asset redistribution. Fonts include OFL notices. The 2D illustrations used AI generation with Pillow refinement. The Blender models used AI-assisted scripting and Cycles baking. The SDK code and documentation were developed with AI assistance.

## Storefronts

[Brand Hub · 360° previews](https://small-hours-assets.vercel.app/) · [itch.io · Bundles, 2D, 3D & audio](https://yaotao3000.itch.io/) · [Fab · Modular 3D & UI](https://www.fab.com/sellers/Small%20Hours) · [CGTrader · FBX & 3D](https://www.cgtrader.com/designers/jamesyao64)
