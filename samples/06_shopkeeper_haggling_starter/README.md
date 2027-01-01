# 06 · Shopkeeper haggling

How much will Pip pay for a honey loaf? Watch the cat’s face while you set a price at the bakery counter.

[MIT](LICENSE) · Unity 6 URP and Godot 4.7 · Desktop mouse and keyboard

## Try it in 30 seconds

1. Drag the slider from **−10%** to **+25%** or tap **Left / Right** to change the price by 1 G. The loaf starts at 100 G.
2. Try 125 G, then click **Make offer** or press **Space**. Pip refuses and tells you the budget. You can still negotiate.
3. Try 112 G. Watch the Gold pop and check the till. **New round** or **Space** starts a fresh sale. **R** resets at any time.

**Godot 4.7.1** · Import [project.godot](godot/project.godot) and press **F5**, or run this command from the sample folder.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) in Unity Hub. After import, choose **Tools → Small Hours → Play Shopkeeper Haggling**. You can also open [Demo.unity](unity/Assets/Bakery/Demo.unity) and press **Play**. Focus the Game view for keyboard input.

## Make one change

Lower `BUDGET` in Godot or `Budget` in Unity from 112 to 105. Try offering 106 G, then 105 G. The slider still covers 90–125 G.

See [Bakery.gd](godot/Bakery.gd) and [Bakery.cs](unity/Assets/Bakery/Bakery.cs). For another URP project, copy [Assets/Bakery/](unity/Assets/Bakery/) with the sibling [Bakery.meta](unity/Assets/Bakery.meta) and keep all nested metadata. Godot paths use this sample’s own `res://` root. Keep the MIT notice with the source and original art.

## Go further

Browse the [Small Hours catalog](https://yaotao3000.itch.io/) or [ask about shop interfaces and trading systems](https://discord.gg/qF94qQgMEW). Commercial products have separate terms.

[Sample index](../) · [itch.io catalog](https://yaotao3000.itch.io/) · [Play Cozy Shopkeeper](https://small-hours-assets.vercel.app/play/cozy-shopkeeper/) · [CGTrader 85% Direct](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
