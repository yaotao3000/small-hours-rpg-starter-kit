# 07 · Fishing tension reel

A bobber, a hungry Sakura Trout and a line that can snap. Reel in short bursts once you see the bite.

[MIT](LICENSE) · Unity 6 URP and Godot 4.7 · Desktop mouse and keyboard

## Try it in 30 seconds

1. Click or press **Space** to cast. Wait until **!** appears above the bobber, then click or press **Space** again within 2.2 seconds.
2. Hold the left mouse button or **Space** to raise tension. Release to lower it. Start easing off just before the marker reaches the right edge of the green band. The spring keeps moving briefly.
3. Fill the catch meter to reveal the **Sakura Trout** card. Lingering at either extreme loses the fish. Click or press **Space** to recast after a catch or a miss. **R** returns to the pier.

**Godot 4.7.1** · Import [project.godot](godot/project.godot) and press **F5**, or run this command from the sample folder.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) in Unity Hub. After import, choose **Tools → Small Hours → Play Fishing Tension Reel**. You can also open [Demo.unity](unity/Assets/Ripple/Demo.unity) and press **Play**. Focus the Game view for keyboard input.

## Make one change

Change the damping coefficient from 7 to 5 in the velocity update. Compare how far the marker coasts after release. The spring advances on fixed physics ticks and the fish adds two periodic pulls.

See [Ripple.gd](godot/Ripple.gd) and [Ripple.cs](unity/Assets/Ripple/Ripple.cs). For another URP project, copy [Assets/Ripple/](unity/Assets/Ripple/) with the sibling [Ripple.meta](unity/Assets/Ripple.meta) and keep all nested metadata. Godot paths use this sample’s own `res://` root. Keep the MIT notice with the source and original art.

## Go further

Browse the [Small Hours catalog](https://yaotao3000.itch.io/) or [ask about fishing and gathering systems](https://discord.gg/qF94qQgMEW). Commercial products have separate terms.

[Sample index](../) · [itch.io catalog](https://yaotao3000.itch.io/) · [Play Cozy Fishing](https://small-hours-assets.vercel.app/play/cozy-fishing/) · [CGTrader 85% Direct](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
