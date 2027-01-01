# 03 · Holographic card foil

A 3D card, a damped spring and an angle-sensitive rainbow sheen. **[MIT](LICENSE)** · Unity 6 URP and Godot 4.7 · Desktop mouse and keyboard

## Try it in 30 seconds

Move from the center to a corner, then release the motion. Watch the card settle. Click to switch the foil off and compare the paper art. Click again to restore it.

**Godot 4.7.1** · From this folder, run the command below or import [project.godot](godot/project.godot) and press **F5**.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) to Unity Hub, let the first import finish, then choose **Tools → Small Hours → Play Card Foil**. You can also open [Demo.unity](unity/Assets/Moonfoil/Demo.unity) and press **Play**. Use 16∶9 for the reference framing.

To use another URP project, copy [Assets/Moonfoil/](unity/Assets/Moonfoil/) and its sibling `Moonfoil.meta` into your project’s `Assets/`. Keep the included metadata so the scene references resolve. Godot source paths start at this sample’s own `res://` root.

## Make one change

Change the force coefficient 110 or damping coefficient 14 in the fixed-step update. The spring moves a real perspective quad. [Foil.gdshader](godot/Foil.gdshader) and [Foil.shader](unity/Assets/Moonfoil/Foil.shader) use the same tilt vector to move the spectral band over a 108 × 152 card face.

## Go further

In the online game, lower Kingsbane’s cost twice in **Compendium** and replay seed `741`. The MIT project here isolates the card tilt and foil shader. The full game source is separate.

[All 12 starters](../) · [Play Roguelike Deckbuilder v2.0](https://small-hours-assets.vercel.app/play/deckbuilder/) · [itch.io](https://yaotao3000.itch.io/) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
