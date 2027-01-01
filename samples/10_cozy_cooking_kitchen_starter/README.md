# 10 · Cozy Cooking Bistro

Make **Honey Toast** for a rabbit chef. Hit the pan timing three times in a row to earn a total of 48 Gold.

[MIT](LICENSE) · Unity 6 URP and Godot 4.7 · Mouse and keyboard

## Try it in 30 seconds

1. Click **Chop** three times. The third tap starts the moving pan marker.
2. Click **Sizzle** while the white marker is in the green band. A miss clears your combo. You can retry on the return sweep without chopping again.
3. Click **Serve Honey Toast**. The first plate earns **+12 Gold**. Click **Next order** and repeat without missing for **+16**, then **+20**. The combo caps at ×3.
4. Press **Space** for the current action, or click the main button. Click **Reset** once or press **R** to clear the order, combo and wallet.

**Godot 4.7.1** · Import [project.godot](godot/project.godot) and press **F5**, or run this from the sample directory.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) in Unity Hub. After import, choose **Tools → Small Hours → Play Cozy Cooking Bistro**. You can also open [Demo.unity](unity/Assets/Bistro/Demo.unity) and press **Play**. Focus the Game view for keys. Unity may need network access on first import for its official packages.

## Make one change

Stop play, edit [Bistro.cs](unity/Assets/Bistro/Bistro.cs) or [Bistro.gd](godot/Bistro.gd), save and run again.

Widen the pan window by setting `SweetMin` and `SweetMax` to `.30f` and `.70f`, or `SWEET_MIN` and `SWEET_MAX` to `0.30` and `0.70`. The band and the hit test use the same bounds. At the default sweep speed the window grows from 0.384 to 0.640 seconds per pass.

Raise `BaseGold` or `BASE_GOLD` from 12 to 20. Each extra combo level adds 4, so two clean dishes now pay 20 and 24. Payout happens only on the transition from Serve to Sold.

## Reuse the scene

For another Unity 6 URP project, copy [Assets/Bistro/](unity/Assets/Bistro/) and [Bistro.meta](unity/Assets/Bistro.meta) together. Keep nested metadata so the menu can locate the scene. Godot uses its own `res://` root. No add-ons, external artwork, audio or saved state are required. Keep the MIT notice with the source and art. Larger commercial suites have separate terms.

[Sample index](../) · [itch.io](https://yaotao3000.itch.io/) · [Play Cozy Cooking](https://small-hours-assets.vercel.app/play/cozy-cooking/) · [CGTrader 85% Direct](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
