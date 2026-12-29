# Unity 6 URP · 60-second shop loop

1. In a Unity 6 URP project, copy this whole folder into **Assets**. If you extracted the Unity ZIP there, the scripts are already under **Assets/examples/unity6/ZeroGCShopLoop**.
2. Create an empty GameObject at unit scale. Add **Zero GC Allocation Probe**. Leave the Inspector defaults alone.
3. Press **Play** and open **Window → General → Console**. To repeat, use **Run shop probe** in the component menu.

Expect **1,302 steps, 217 sales, 217 rejected attempts and 1,083 gold**. A three-ticket queue cycles through prices of 3, 5 and 7. Each customer tries twice. The first try is early. Changing the shelf layout can break the second try, so check the totals before interpreting the byte count.

The probe warms 180 steps on a separate shop. A 128-byte control allocation tests the thread counter before timing. Look for **thread allocation 0 B** on a warmed Mono run. An unavailable counter, heap deltas and editor-wide activity cannot establish that result. Profile a development player before making frame-level claims.

To connect a real shelf, cache local anchors in a fixed array and pass a raycast hit to `Nearest`. Handle −1 before indexing. Queue overflow returns false. Set up any visuals and labels outside the measured loop.

[Read the DEV.to walkthrough](https://dev.to/yaotao3000/zero-gc-gameplay-loops-in-unity-6-urp-how-we-measured-0-b-over-1302-cozy-shop-simulation-steps-3n03) · [Small Hours storefront](https://www.fab.com/sellers/Small%20Hours) · [Free starters](https://small-hours-assets.vercel.app/free) · [Full SDK](https://github.com/yaotao3000/small-hours-rpg-starter-kit)
