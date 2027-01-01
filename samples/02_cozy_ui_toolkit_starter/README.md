# 02 · Cozy HUD & parchment dialogue

Three hearts, a gold counter and a three-page conversation with Pip. **[MIT](LICENSE)** · Unity 6 URP and Godot 4.7 · Desktop mouse and keyboard

## Try it in 30 seconds

Click anywhere or press **Space**. The page counter advances with each line and returns to the first line after page three.

**Godot 4.7.1** · From this folder, run the command below or import [project.godot](godot/project.godot) and press **F5**.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) to Unity Hub, let the first import finish, then choose **Tools → Small Hours → Play Cozy Dialogue**. You can also open [Demo.unity](unity/Assets/Parchment/Demo.unity) and press **Play**. Use 16∶9 for the reference framing.

To use another URP project, copy [Assets/Parchment/](unity/Assets/Parchment/) and its sibling `Parchment.meta` into your project’s `Assets/`. Keep the included metadata so the scene references resolve. Godot source paths start at this sample’s own `res://` root.

## Make one change

Change the three lines in [Parchment.gd](godot/Parchment.gd) or [Parchment.cs](unity/Assets/Parchment/Parchment.cs). In Unity, [Hud.uxml](unity/Assets/Parchment/Hud.uxml) defines the tree and [Hud.uss](unity/Assets/Parchment/Hud.uss) sets the colors and layout. In Godot, edit the `Panel` style and `Hud` variation in the Control’s Theme. The currency display is a fixed example.

## Go further

[**Cozy RPG & Shop UI System**](https://yaotao3000.itch.io/cozy-rpg-shop-ui-system) · Build a shop with six connected screens and four themes. See the product page for pricing. The MIT sample works on its own.

[All 12 starters](../) · [Play Cozy Dialogue](https://small-hours-assets.vercel.app/play/cozy-dialogue/) · [itch.io](https://yaotao3000.itch.io/) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
