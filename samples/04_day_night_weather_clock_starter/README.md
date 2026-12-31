# 04 · Day, night & weather

A 24-hour valley lighting cycle, window lights, rain and petals. **[MIT](LICENSE)** · Unity 6 URP and Godot 4.7 · Desktop mouse and keyboard

## Try it in 30 seconds

Click to swap petals and rain. Press **Space** to pause the clock, then step one hour at a time with **←** and **→**. Cross midnight and watch the windows stay lit. Weather continues while the clock is paused.

**Godot 4.7.1** · From this folder, run the command below or import [project.godot](godot/project.godot) and press **F5**.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) to Unity Hub, let the first import finish, then choose **Tools → Small Hours → Play Weather Clock**. You can also open [Demo.unity](unity/Assets/Seasons/Demo.unity) and press **Play**. Use 16∶9 for the reference framing.

To use another URP project, copy [Assets/Seasons/](unity/Assets/Seasons/) and its sibling `Seasons.meta` into your project’s `Assets/`. Keep the included metadata so the scene references resolve. Godot source paths start at this sample’s own `res://` root.

## Make one change

A full day takes 48 seconds. Edit the eight color stops in [Seasons.gd](godot/Seasons.gd) or [Seasons.cs](unity/Assets/Seasons/Seasons.cs). The gradient tints the 2D scene, with an extra layer for lit windows and stars. Match the first and last colors for a smooth midnight transition.

## Go further

[**Cozy Farming & Weather Core**](https://yaotao3000.itch.io/) · Ask about the farming and weather simulation. The link opens the itch.io catalog. Check availability on Discord. The commercial Pro Suites span **$19.99–$79.99**. The MIT sample works on its own.

[All five samples](../) · [itch.io](https://yaotao3000.itch.io/) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
