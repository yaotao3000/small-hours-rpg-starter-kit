# 11 · Cozy Pet Companion

- **Unity 6000.3.30f1 URP** — Add [unity/](unity/) in Hub. Let the official packages resolve, then choose **Tools → Small Hours → Play Cozy Pet Companion**. You can also open [Demo.unity](unity/Assets/Companion/Demo.unity) and press Play.
- **Godot 4.7.1** — Import [project.godot](godot/project.godot) and press F5. To play from this folder, run `godot --audio-driver Dummy --path godot`.

## Earn the sun hat

1. Click **Feed** once. A salmon bowl appears and the Heart Bond bar gains 30 XP.
2. Click **Brush**, press near one cheek and drag across to the other cheek without leaving Mochi. A 200-pixel horizontal stroke in either direction earns 30 XP. A short stroke resets on release and leaves the brush selected.
3. Click **Toss ball**. Let Mochi chase the ball and bring it back for 40 XP. The return takes 2.4 seconds.
4. At 100 XP Mochi reaches Lv 2 and puts on a sun hat. You can repeat any action. Bond stops at 100. Click **Reset** or press **R** to return to Lv 1, even during fetch. Progress lasts for this session.

## Change the feel

In C#, change `FeedXP` from 30 to 60. The first meal fills 60% of the bar. In GDScript, change `SWIPE_PIXELS` from 200.0 to 100.0 for a shorter stroke. Stop play before editing, then save and replay. The two source projects are independent. Mirror the change in the other language for parity.

The scene uses a 1280 × 720 coordinate system. The same scale applies to drawing and input. Look at `Bond` or `bond` for the cap and at the fetch timer for the single reward on return.

[Read Companion.cs](unity/Assets/Companion/Companion.cs) · [Read Companion.gd](godot/Companion.gd) · [MIT code and original art](LICENSE)

[itch.io](https://yaotao3000.itch.io/) · [Play Cozy Pet Companion](https://small-hours-assets.vercel.app/play/cozy-pet/) · [CGTrader 85% Direct](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
