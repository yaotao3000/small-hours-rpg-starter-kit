# 05 · Bitmask road autotiler

A paintable road map with all 16 cardinal connections. **[MIT](LICENSE)** · Unity 6 URP and Godot 4.7 · Desktop mouse and keyboard

## Try it in 30 seconds

Start a left drag on grass to lay a road. Start on an existing road to erase. Cut the central crossing and watch the four neighbors change. Press **R** to restore the board.

**Godot 4.7.1** · From this folder, run the command below or import [project.godot](godot/project.godot) and press **F5**.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) to Unity Hub, let the first import finish, then choose **Tools → Small Hours → Play Road Autotiler**. You can also open [Demo.unity](unity/Assets/Trail/Demo.unity) and press **Play**. Use 16∶9 for the reference framing.

To use another URP project, copy [Assets/Trail/](unity/Assets/Trail/) and its sibling `Trail.meta` into your project’s `Assets/`. Keep the included metadata so the scene references resolve. Godot source paths start at this sample’s own `res://` root.

## Make one change

Inspect `mask` in [Trail.gd](godot/Trail.gd) or `Mask` in [Trail.cs](unity/Assets/Trail/Trail.cs). North adds 1, east 2, south 4 and west 8. A tile with only north and east neighbors uses index 3. Outside the board counts as empty. The [4 × 4 atlas](godot/art/Tiles.png) runs from 0 to 15 in row order with 20 px cells. Replace the art without changing the solver.

## Go further

[**Isometric Cozy Town Builder**](https://yaotao3000.itch.io/) · Ask about the isometric town construction system. The link opens the itch.io catalog. Check availability on Discord. The commercial Pro Suites span **$19.99–$79.99**. The MIT sample works on its own.

[All five samples](../) · [itch.io](https://yaotao3000.itch.io/) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
