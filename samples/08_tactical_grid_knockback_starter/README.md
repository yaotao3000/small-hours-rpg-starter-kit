# 08 · Tactical grid knockback

Push the Ember Imp one tile. The gold arrow shows where it will land before you spend your attack.

[MIT](LICENSE) · Unity 6 URP and Godot 4.7 · Desktop mouse and keyboard

## Try it in 30 seconds

1. Hover over a blue tile to see its shortest route. Click the tile immediately left of the red imp, or click **Move to marker** for that move.
2. Check the gold landing arrow and **−6 HP / BUMP +1** preview. Click **Bash now**, click the imp or press **Space**. Its HP drops from 12 to 6.
3. Click **Undo Move** or press **U** to restore the whole turn, including the imp’s position and HP. Stand below the imp to push it upward instead. **Space** also takes the suggested move from the starting position. **R** resets.

**Godot 4.7.1** · Import [project.godot](godot/project.godot) and press **F5**, or run this command from the sample folder.

```sh
godot --audio-driver Dummy --path godot
```

**Unity 6000.3.30f1** · Add [unity/](unity/) in Unity Hub. After import, choose **Tools → Small Hours → Play Tactical Grid Knockback**. You can also open [Demo.unity](unity/Assets/Bastion/Demo.unity) and press **Play**. Focus the Game view for keyboard input.

## Make one change

Raise `STEPS` in Godot or `Steps` in Unity from 4 to 5. Check which extra squares turn blue. A* uses four directions, unit costs and a Manhattan heuristic. Rocks and the imp block movement. The preview and the attack share a landing check.

See [Bastion.gd](godot/Bastion.gd) and [Bastion.cs](unity/Assets/Bastion/Bastion.cs). For another URP project, copy [Assets/Bastion/](unity/Assets/Bastion/) with the sibling [Bastion.meta](unity/Assets/Bastion.meta) and keep all nested metadata. Godot paths use this sample’s own `res://` root. Keep the MIT notice with the source and original art.

## Go further

Browse the [Small Hours catalog](https://yaotao3000.itch.io/) or [ask about turn-based combat systems](https://discord.gg/qF94qQgMEW). Commercial products have separate terms.

[Sample index](../) · [itch.io catalog](https://yaotao3000.itch.io/) · [Superhive](https://superhivemarket.com/creators/small-hours) · [CGTrader 85% Direct](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
