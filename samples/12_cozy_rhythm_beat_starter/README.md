# 12 · Cozy Rhythm Beat-Clock

- **Unity 6000.3.30f1 URP** — Add [unity/](unity/) in Hub. Let the official packages resolve, then choose **Tools → Small Hours → Play Cozy Rhythm Beat-Clock**. You can also open [Demo.unity](unity/Assets/BeatClock/Demo.unity) and press Play.
- **Godot 4.7.1** — Import [project.godot](godot/project.godot) and press F5. To play from this folder, run `godot --audio-driver Dummy --path godot`.

## Play a 24-note set

1. Before starting, drag **Offset** between −150 and +150 ms or tap the arrow keys in 1 ms steps. Use a positive value when your presses arrive late. This shifts judgement and leaves the visible beat grid in place. Offset locks during play and lasts until you close the project.
2. Press **Space** or click **Start**. Count four beats with the fox. Tap **D F J K** from left to right, or click a lane, as its note crosses the gold line. The chart uses a silent 108 BPM clock. The bard, line flash and notes share the beat.
3. A correct tap within ±45 ms earns **Perfect** (100 points). Through ±95 ms it earns **Good** (60 points). A wrong lane inside the window or an expired note is a **Miss**. Earlier taps are ignored. Errors round to whole milliseconds.
4. Every four hits raise Fever, up to ×4. The fourth hit already pays double. A miss clears the streak. The last note opens the rank screen immediately. Try **R** at any time or **Space** on the result screen.

Accuracy is the whole percent of base points earned before Fever. S starts at 95%, A at 85%, B at 70% and C below 70%. For example, 22 Perfect, one Good and one Miss yield 94% and rank A.

## Edit your own set

In C#, set `FeverStep` to 3 for ×2 on the third hit. In GDScript, set `PERFECT_MS` to 80 to count a 67 ms late press as Perfect. Keep Perfect within Good and the Fever step positive. Save and replay after editing. The two projects are independent.

`Chart` and `CHART` contain lane numbers 0 through 3 in D F J K order. The first note is due at beat four, followed by one per beat. Edit these arrays to change the pattern. Each deadline is calculated from the note index and BPM, so a late frame never pushes later notes back.

[Read BeatClock.cs](unity/Assets/BeatClock/BeatClock.cs) · [Read BeatClock.gd](godot/BeatClock.gd) · [MIT code and original art](LICENSE)

[itch.io](https://yaotao3000.itch.io/) · [Play Beat Kitchen](https://small-hours-assets.vercel.app/play/cozy-rhythm/) · [CGTrader 85% Direct](https://www.cgtrader.com/designers/jamesyao64?referral_id=15112658) · [Fab](https://www.fab.com/sellers/Small%20Hours) · [Discord](https://discord.gg/qF94qQgMEW)
