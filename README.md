# Small Hours · Universal Game Asset SDK

[**v2.2.0**](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/tag/v2.2.0)　·　**Godot 4.7+ Forward+**　·　**Unity 6 URP**　·　[MIT code](sdk/LICENSE)　·　[Commercial starter art terms](LICENSE.txt)

<p align="center">
<a href="https://www.fab.com/listings/f0c04ff1-e26b-4dea-91df-ff860915a70a"><img src="docs/media/fab-viking-fjordhold.jpg" width="25%" alt="Fjordhold longship at the timber village quay"></a><a href="https://www.fab.com/listings/33502365-75a7-4f1f-8b3a-1e7fad064286"><img src="docs/media/fab-aegean-santorini.jpg" width="25%" alt="Whitewashed Aegean villas above a blue harbor"></a><a href="https://www.fab.com/listings/c7e5e674-4763-48a1-a288-e5e5eee78a2b"><img src="docs/media/fab-xibalba-temple.jpg" width="25%" alt="Xibalba step pyramid in the jungle"></a><a href="https://www.cgtrader.com/3d-print-models/miniatures/architectural/shoguns-pagoda-and-torii-shrine-24-samurai-oni-32mm-stls"><img src="docs/media/cgtrader-tabletop-stl.jpg" width="25%" alt="Samurai and oni tabletop miniature render"></a>
</p>

Build a tavern HUD, inspect every cut in a nine-slice skin, or put a rigged monster on a lit turntable. The Godot project opens directly in a live asset browser. The same pack format feeds Unity editor tools and runtime components.

[Start in five minutes](docs/00-HANDBOOK-INDEX.md) · [Drop in a pack](docs/01-ARCHITECTURE-AND-DROP-IN-PACKS.md) · [API reference](docs/06-API-REFERENCE.md) · [中文速查](docs/00-HANDBOOK-INDEX.md) · [Live 360° Catalog](https://small-hours-assets.vercel.app/) · [itch.io Store](https://yaotao3000.itch.io/) · [Fab Store](https://www.fab.com/sellers/Small%20Hours)

## Level 1 Free Starters → Commercial Storefronts

Start with a small scene or a test print. The banner shows the complete sets.
The three Fab starters and the printable models are separate downloads.

| [Fab · 21+ live listings](https://www.fab.com/sellers/Small%20Hours) | Free download | Full environment |
| --- | --- | --- |
| Fjordhold · Nordic Viking Village | [Free 12-Asset Starter](https://www.fab.com/listings/bb0f8a5e-dc4f-436f-ae4e-ea66a802ce4f) | [Complete 132-Asset Kit](https://www.fab.com/listings/f0c04ff1-e26b-4dea-91df-ff860915a70a) |
| Aegean Cliffside Villa & Harbor | [Free 12-Asset Starter](https://www.fab.com/listings/d206a08d-8864-47ee-b35a-248da798faff) | [Complete 132-Asset Kit](https://www.fab.com/listings/33502365-75a7-4f1f-8b3a-1e7fad064286) |
| Xibalba · Overgrown Jungle Temple | [Free 12-Asset Starter](https://www.fab.com/listings/762a1053-b755-4a40-a031-fe8e23b0150b) | [Complete 132-Asset Kit](https://www.fab.com/listings/c7e5e674-4763-48a1-a288-e5e5eee78a2b) |

| Storefront | Explore the collection | Try it free |
| --- | --- | --- |
| [Small Hours on CGTrader](https://www.cgtrader.com/jamesyao64) | 45 live listings · 10 tabletop series · 240 watertight STLs, including 28–32 mm figures and 75 mm busts | [10 free test-print packs](docs/TABLETOP-PRINTS.md) |
| [Small Hours on itch.io](https://yaotao3000.itch.io/) | 76 public releases, including 2D RPG art and PSX 3D kits for Godot and Unity | [Cozy Fantasy RPG UI](https://yaotao3000.itch.io/free-cozy-fantasy-rpg-ui-godot-unity) |
| [Small Hours Brand Hub](https://small-hours-assets.vercel.app/) | Rotate 3D models and compare finishes in the browser | [Free library](https://small-hours-assets.vercel.app/free) |

## Engineering Guides & Live 3D Showcases

Rotate a starter model in your browser and switch between two finishes.

| Live 3D showcase | Model and finishes | ArtStation breakdown |
| --- | --- | --- |
| [Fjordhold Viking Village](https://small-hours-assets.vercel.app/fjordhold) | Drakkar longship in autumn and winter | [Longship LODs and colliders](https://www.artstation.com/artwork/EYbgE2) |
| [Aegean Cliffside Villa](https://small-hours-assets.vercel.app/aegean) | Shuttered window in whitewash and weathered ochre | [Villa modules and wireframes](https://www.artstation.com/artwork/kwZozn) |
| [Xibalba Jungle Temple](https://small-hours-assets.vercel.app/xibalba) | Jade altar in daylight and torchlight | [Temple lighting and colliders](https://www.artstation.com/artwork/V8G4D4) |

**Engineering guides on DEV.to**

- [Godot 4 and Blender · Keep autumn and winter materials in sync across three LODs](https://dev.to/yaotao3000/how-we-built-dual-season-modular-3d-environments-autumn-winter-with-2k-orm-textures-3-lods--280a)
- [Unity 6 URP · How we measured 0 B of managed allocations over 1,302 shop simulation steps](https://dev.to/yaotao3000/zero-gc-gameplay-loops-in-unity-6-urp-how-we-measured-0-b-over-1302-cozy-shop-simulation-steps-3n03)
- [Blender · Check 240 tabletop STLs for watertight meshes and plan a 28 mm test print](https://dev.to/yaotao3000/engineering-240-watertight-tabletop-stls-in-blender-manifold-checks-support-free-limits-and-a-28-2mid)

See the [Sands of the Pharaoh breakdown on ArtStation](https://www.artstation.com/artwork/Aov5EW) for one of the [10 tabletop sets on CGTrader](https://www.cgtrader.com/designers/jamesyao64).

**Godot Asset Library** · Submission `#25666` is pending review. [Download the v2.2.0 add-on from GitHub](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/download/v2.2.0/small-hours-godot-addon-v2.2.0.zip).

## 3D pipeline tools

| Editor | First task |
| --- | --- |
| [Unreal Engine 5](tools/3d-pipeline/ue5_orm_material_validator.py) | Select textures and meshes. Check linear ORM masks, normal settings and reference dimensions before applying any fixes. |
| [Blender 4.x / 5.x](tools/3d-pipeline/blender_dual_mood_swapper.py) | Select objects and run the script to switch Dry/Wet or Day/Night map pairs. Run again to reverse. |
| [Godot 4.7+](tools/3d-pipeline/godot4_lod_and_mood_switcher.gd) | Switch two PBR materials and configure native distance LOD and far culling. |

[Setup and conventions](tools/3d-pipeline/) · [Download the Godot add-on](downloads/small-hours-godot-addon-v2.2.0.zip) · [Try the RPG item counter](addons/small_hours_sdk/) · [Asset Library submission fields](docs/GODOT_ASSET_LIBRARY_SUBMISSION.md)

![The live Small Hours icon library showing 32 painted icons, five rarity frames, a portrait and nine atlas cells](previews/sdk-hub-icon-browser.jpg)

## Run the kit

```sh
git clone https://github.com/yaotao3000/small-hours-rpg-starter-kit.git
cd small-hours-rpg-starter-kit
```

**Godot**　Open [project.godot](project.godot), wait for imports and press **F5**. Use the tabs to change scenes. Open [Pack diagnostics](previews/sdk-pack-diagnostics.jpg) to see installed packs, source counts and optional links to related assets. The free checkout contains 46 UI textures, 32 icons, five GLBs and 15 model animations.

**Unity**　Copy [the Unity SDK](sdk/unity6/) into Assets in a Unity 6 URP project with uGUI. Keep its Editor folder. Follow the [two import menus and Inspector setup](docs/00-HANDBOOK-INDEX.md) and add the [quickstart component](examples/unity6/SmallHours_QuickstartExample.cs). Supply your imported models and Animator Controller.

## Six live Godot examples

| Open with F6 | Try this |
| --- | --- |
| [01 · Lantern Inn](examples/godot4/01_cozy_rpg_hud_and_inventory/tavern.tscn) | Drink a vial, trade with Bram, accept the letter and collect the quest reward. |
| [02 · Nine-slice workshop](examples/godot4/02_nine_slice_theme_builder/theme_builder.tscn) | Resize a tooltip, compare four button states and inspect source margins. |
| [03 · Icon library](examples/godot4/03_icon_browser_and_rarity_slots/icon_browser.tscn) | Search by stem, compare walnut and parchment, then inspect a sliced portrait. |
| [04 · Character stage](examples/godot4/04_3d_character_and_boss_stage/stage.tscn) | Orbit Goblin Raider, trigger a slime hop, switch lighting and inspect wireframe. |
| [05 · Trap vault](examples/godot4/05_3d_interactive_trap_vault/vault.tscn) | Press C for the chest, S for spikes and T for both. Inspect the espresso machine independently. |
| [06 · Master hub](examples/godot4/06_master_sdk_hub/master_hub.tscn) | Jump between examples and inspect installed packs, source totals and module availability. |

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
   Six runnable scenes                  Quickstart component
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

## Release v2.2.0 · Downloads and source

| Distribution | Get it | Contents |
| --- | --- | --- |
| Full SDK | [Download the latest release](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/latest) · [project entry](project.godot) | Select Source code (zip) for all six examples, starter art and tools. |
| Godot add-on | [Installable ZIP](downloads/small-hours-godot-addon-v2.2.0.zip) · [Source and guide](addons/small_hours_sdk/) | Two nodes for PBR finishes, distance LOD and inventory counts. Enable Small Hours SDK under Project Settings → Plugins. |
| Godot adapter | [Download Godot ZIP](downloads/small-hours-godot4-v2.2.0.zip) · [Source](sdk/godot4/) · [examples](examples/godot4/) | Nine runtime scripts including the trap helper. Keep the starter art paths for the examples. |
| Unity adapter | [Download Unity ZIP](downloads/small-hours-unity6-v2.2.0.zip) · [Source](sdk/unity6/) · [example](examples/unity6/) | Two editor tools, seven runtime classes and one integration example. |
| Individual free starter archives | [Original v1.0.0 distribution](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/tag/v1.0.0) | Separate source art and engine packages for the original starters. |

Both adapter ZIPs include code, an installation README and the MIT license. Extract the Godot ZIP at the project root or the Unity ZIP inside Assets. Use the full checkout for the bundled artwork and runnable Godot scenes.

## Engineering handbook

| Get started | Build the presentation | Integrate and ship |
| --- | --- | --- |
| [00 · Quickstart / 中文](docs/00-HANDBOOK-INDEX.md) | [02 · 97 slice references](docs/02-2D-UI-NINE-SLICE-AND-THEMING.md) | [05 · Music and effects](docs/05-AUDIO-ADAPTIVE-MUSIC-AND-SFX.md) |
| [01 · Architecture and packs](docs/01-ARCHITECTURE-AND-DROP-IN-PACKS.md) | [03 · Icons and sprites](docs/03-ICONS-SPRITES-AND-2D-ART-PIPELINE.md) | [06 · API and signals](docs/06-API-REFERENCE.md) |
| [Original tavern scene](hearth.tscn) | [04 · PBR, rigs and traps](docs/04-3D-PBR-RIGGING-AND-ANIMATION.md) | [07 · Troubleshooting and FAQ](docs/07-TROUBLESHOOTING-AND-FAQ.md) |

**Verification**　The [Godot suite](verification/run_sdk_tests.gd) runs the real main scene on Godot 4.7.1 Metal Forward+ and captures the icon browser, character stage and diagnostics drawer. The [Python checker](verification/check_sdk.py) checks source structure, documented signatures, links and image dimensions. Unity changes have static coverage. Validate import and gameplay in your target Unity project.

**Rights and production**　The [MIT license](sdk/LICENSE) covers code. The [starter asset license](LICENSE.txt) permits commercial games and excludes standalone asset redistribution. Fonts include OFL notices. The 2D illustrations used AI generation with Pillow refinement. The Blender models used AI-assisted scripting and Cycles baking. The SDK code and documentation were developed with AI assistance.

## Storefronts

[Brand Hub · 360° previews](https://small-hours-assets.vercel.app/) · [itch.io · Bundles, 2D, 3D & audio](https://yaotao3000.itch.io/) · [Fab · Modular 3D & UI](https://www.fab.com/sellers/Small%20Hours) · [CGTrader · FBX & 3D](https://www.cgtrader.com/designers/jamesyao64)
