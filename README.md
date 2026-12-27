# Small Hours RPG Starter Kit (Godot 4.7+ & Unity 6 URP)

**One unified open-source RPG starter codebase + plug-and-play free commercial 2D UI & 3D PBR starters.**  
Clone **one** repo, press **F5** in Godot 4.7+, and swap in any Small Hours free or paid pack under `packs/` with **zero glue code**.

![Cozy RPG UI Live Demo](previews/cozy-rpg-ui-demo.gif)

## Direct Standalone Free Starter Downloads (No Sign-Up)
Grab the full repo via `git clone`, or download individual dual-engine commercial starter ZIPs (including FBX, loose 2K PBR PNGs & Unity 6 `.unitypackage`s) from **[Release v1.0.0](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/tag/v1.0.0)**:

| Drop-In Pack | Engine Support | Contents |
| --- | --- | --- |
| **The Lantern Parchment UI (Free)** | Godot 4.7 + Unity 6 | 46 modular UI PNGs, 32 painted 64×64 RPG icons, exact 9-slice specs, playable tavern HUD/Inventory/Dialogue/Quest demo |
| **Goblin Raider v3.0 (Free)** | Godot 4.7 + Unity 6 URP | 24,334 smooth tris, Unity Humanoid rig, 6 animations, 2K PBR |
| **Emerald Slime King v3.0 (Free)** | Godot 4.7 + Unity 6 URP | 24,784 smooth tris, 10 bones, 5 animations, 2K PBR |
| **Dungeon Traps Starter v3.0 (Free)** | Godot 4.7 + Unity 6 URP | Royal Treasure Chest + 9-Spike Floor Trap (4 animations, 2K PBR) |
| **Vintage Espresso Machine v2.1 (Free)** | Godot 4.7 + Unity 6 URP | 15,432 tris, café-accurate stacked cups, 2K PBR |

## One Reusable Architecture (Zero Code Fragmentation)
- **`core/godot4/` (MIT)**: Shared `SmallHoursPackRegistry`, `SmallHoursThemeBuilder` (9-slice), `SmallHoursStage3D` (orbit/zoom + auto animation discovery), and `unified_launcher.tscn` switching live between 2D RPG UI and the 3D Asset Stage.
- **`core/unity6/` (MIT)**: Verified Unity 6000.3.30f1 `SmallHours_Unity9SliceAutoSetup.cs` (1-click Sprite border configurator) and `SmallHours_AnimStageController.cs`.
- **`packs/`**: Uniform `pack.json` drop-in convention — see [`docs/DROP-IN-PACK-SPEC.md`](docs/DROP-IN-PACK-SPEC.md).

### 3D v3.0 Sculpt & Normal-Bake Previews
| Royal Chest v3.0 | Goblin Raider v3.0 | Emerald Slime King v3.0 |
| --- | --- | --- |
| ![Chest v3](previews/chest-v3-glowup.jpg) | ![Goblin v3](previews/goblin-v3-glowup.jpg) | ![Slime v3](previews/slime-v3-glowup.jpg) |

## Transparency & Licenses
- **Code**: MIT License (`core/godot4/`, `core/unity6/`).
- **Free Starter Assets**: Royalty-free for personal and commercial games (standalone asset-pack redistribution excluded).
- **AI & Craft Disclosure**: 2D tavern backdrop, portraits & icon illustrations were generated with AI image generation and refined in Python/Pillow; 3D models were built in Blender 4.5.9 using AI-assisted Python sculpting/rigging scripts with genuine Cycles high-to-low 2K PBR baking; all Godot 4.7 GDScript & Unity 6 C# framework code was authored in code and verified with zero errors.

---
*Built by **[Small Hours](https://small-hours-assets.vercel.app/)** · Storefronts: [itch.io](https://yaotao3000.itch.io/) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [CGTrader](https://www.cgtrader.com/designers/jamesyao64)*
