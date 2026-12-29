# Small Hours · Unity 6 adapter · v2.3.0

Seven runtime scripts, two editor tools and two examples.
The code-only ZIP contains no artwork, audio or Unity project.

## Install in three steps

1. Open a Unity 6 URP project with Unity UI (uGUI) installed.
   Replace older copies of the scripts to avoid duplicate classes.
2. Extract the ZIP inside `Assets/`. Keep `sdk/unity6/Editor/` separate
   from `Runtime/` and leave the example in `examples/unity6/`.
   Wait for compilation and check **Tools → Small Hours**.
3. Add `SmallHours_QuickstartExample` to a GameObject. Assign a legacy
   uGUI Text to **Status** and connect a uGUI Button’s **On Click**
   to **Drink**. On a fresh save, enter Play mode and click once.
   HP should rise from 62 to 92 without an art pack.

## Try the shop simulation

Add `ZeroGCAllocationProbe` from `examples/unity6/ZeroGCShopLoop/` to a new
empty GameObject and press Play. The Console should report 217 sales, 217
rejections and 1,083 gold. The included example README explains the counters.

## Add a pack

Place `UI_9Slice_Specs.txt` next to `ui_kit/` under `Assets/Art/`.
For Complete, keep `UI_9Slice_Specs_Complete.json` next to `ui_themes/`.
Use the matching command under **Tools → Small Hours**.

- **Set up Free UI sprites** or **Set up Complete UI sprites** builds
  a theme database. Assign it to `SmallHours_ThemeApplier`.
- Select your icon folder and run **Batch Import Icons & Build Catalog**.
  Assign the catalog to **Icons** on the example component.

[Full SDK and starter art](https://github.com/yaotao3000/small-hours-rpg-starter-kit) · [8-Chapter Developer Handbook](https://github.com/yaotao3000/small-hours-rpg-starter-kit/blob/main/docs/00-HANDBOOK-INDEX.md)

## Compatible Drop-In Asset Packs & Storefronts

- [Brand Hub · 360° previews](https://small-hours-assets.vercel.app/) · [Free library](https://small-hours-assets.vercel.app/free)
- [itch.io · Bundles, 2D, 3D & audio](https://yaotao3000.itch.io/)
- [Fab · Modular 3D & UI](https://www.fab.com/sellers/Small%20Hours)
- [CGTrader · FBX & 3D](https://www.cgtrader.com/designers/jamesyao64)
- [Fantasy RPG v3.0 Complete Studio Bundle](https://itch.io/s/249201/small-hours-fantasy-rpg-v30-complete-studio-bundle)

## License and support

Keep the [MIT code license](../LICENSE) with copies of the adapter.
Asset packs have their own terms. [Small Hours support](https://small-hours-assets.vercel.app/unity-support)
