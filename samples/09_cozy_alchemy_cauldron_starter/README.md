# 09 · Cozy Alchemy Cauldron

Brew a mint-green **Meadow Heart** in one lap. Watch the liquid change as you work the spoon.

[MIT](LICENSE) · Unity 6 URP and Godot 4.7 · Mouse and keyboard

## Try it in 30 seconds

1. Click **Mint**, **Sun cap** and **Rose**. Each tile turns green. Click a tile again to put it back. Changing the mix clears your progress.
2. Hold **Crush** or **Space** until Fineness reaches 100%. Click **Heat** or press **H** to turn the flame on. The same control turns it off.
3. Press and drag around the inside of the liquid. Follow the oval in one direction until Stir reaches 100%. Lifting the spoon keeps your progress. Reversing direction unwinds the mix.
4. Click **Brew Meadow Heart** or press **B** for the Masterwork bottle. Click **Reset** or press **R** for a fresh pot.

**Godot 4.7.1** · Import [project.godot](godot/project.godot) and press **F5**, or run this from the sample directory.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) in Unity Hub. After import, choose **Tools → Small Hours → Play Cozy Alchemy Cauldron**. You can also open [Demo.unity](unity/Assets/Cauldron/Demo.unity) and press **Play**. Focus the Game view for keys. Unity may need network access on first import for its official packages.

## Make one change

Stop play, edit [Cauldron.cs](unity/Assets/Cauldron/Cauldron.cs) or [Cauldron.gd](godot/Cauldron.gd), save and run again.

Cut `CrushSeconds` from `1.4f` to `.7f` in C#, or `CRUSH_SECONDS` from `1.4` to `0.7` in GDScript. Hold Crush again. The bar now fills in half the time.

For a longer stir, change `Turns` or `TURNS` to 2. A full circle now gives 50%. The stir function scales the pot to a unit circle, sums signed angle changes and ignores jumps through the center. The same progress value blends the color and unlocks the bottle.

## Reuse the scene

For another Unity 6 URP project, copy [Assets/Cauldron/](unity/Assets/Cauldron/) and [Cauldron.meta](unity/Assets/Cauldron.meta) together. Keep nested metadata so the menu can locate the scene. Godot uses its own `res://` root. No add-ons, external artwork, audio or saved state are required. Keep the MIT notice with the source and art. Larger commercial suites have separate terms.

[Sample index](../) · [itch.io](https://yaotao3000.itch.io/) · [Play Cozy Alchemy](https://small-hours-assets.vercel.app/play/cozy-alchemy/) · [CGTrader 85% Direct](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
