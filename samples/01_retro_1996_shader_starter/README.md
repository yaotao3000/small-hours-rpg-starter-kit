# 01 · Retro 1996

Screen-space vertex snap and 4×4 Bayer dither on a rotating lighthouse. **[MIT](LICENSE)** · Unity 6 URP and Godot 4.7 · Desktop mouse and keyboard

## Try it in 30 seconds

Press **V** to unlock the silhouette from the pixel grid. Press **D** to remove the checker pattern from the red stripes. Toggle either effect independently.

**Godot 4.7.1** · From this folder, run the command below or import [project.godot](godot/project.godot) and press **F5**.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) to Unity Hub, let the first import finish, then choose **Tools → Small Hours → Play Retro 1996**. You can also open [Demo.unity](unity/Assets/Beacon/Demo.unity) and press **Play**. Use 16∶9 for the reference framing.

To use another URP project, copy [Assets/Beacon/](unity/Assets/Beacon/) and its sibling `Beacon.meta` into your project’s `Assets/`. Keep the included metadata so the scene references resolve. Godot source paths start at this sample’s own `res://` root.

## Make one change

Try a smaller virtual screen. Change `rows` in [Retro.gdshader](godot/Retro.gdshader) or `_Rows` in [Retro.shader](unity/Assets/Beacon/Retro.shader) from 144 to 96. The vertex stage rounds projected coordinates and restores clip-space depth. The fragment stage indexes a 4×4 threshold matrix at the same resolution.

## Go further

[**Retro 1996 & Cozy Shader Pro Suite**](https://yaotao3000.itch.io/retro-1996-cozy-shader-pro-suite) · Explore 25 looks in two shader galleries. See the product page for pricing. The MIT sample works on its own.

[All 12 starters](../) · [Play Retro 1996](https://small-hours-assets.vercel.app/play/retro-1996/) · [itch.io](https://yaotao3000.itch.io/) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
