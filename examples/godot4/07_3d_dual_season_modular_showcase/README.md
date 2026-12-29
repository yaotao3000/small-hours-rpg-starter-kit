# 07 · Fjordhold harbor

Open the repository's root [project.godot](../../../project.godot) in Godot 4.7+ Forward+. After import, press **F5 → 07 · Fjordhold 3D**. For a standalone view, open [showcase.tscn](showcase.tscn) and press **F6**. No plugin activation, external pack or network request is needed.

| Key | What to inspect |
| --- | --- |
| **M** | Watch the sail, shields and planks change between Autumn timber and Winter frost. Each swap reuses the same geometry. |
| **G** | Add a whole pier bay with a brazier, barrel and shield. The centres are −4, 0 and 4 m along X. After three bays, reopen the tab to start over. |
| **L** | Cycle the camera through 16, 25 and 39 m. Godot changes geometry at 21 and 32 m. The longer lens keeps the ship in view. |
| **C** | Walk the pier with WASD and turn with the arrow keys. Press C again to orbit. L returns to an orbit distance. |

[showcase.gd](showcase.gd) creates one [SmallHoursLODAndMood](../../../addons/small_hours_sdk/) per object. Each level shares a world-space bounding box, so the renderer and HUD agree on the active level for the whole diorama. With one bay the authored meshes total **64,256 / 21,912 / 6,192 triangles**. These counts exclude water, sky and HUD. The deck uses a 4 m stave panel laid flat. The walk camera is constrained to the pier bounds and has no physics controller.

## Source and rights

© 2026 Small Hours. The **Fjordhold Viking Village Free Starter v1.0** supplied DrakkarLongship, StaveWallBay, IronBrazier, MeadBarrel and VikingShieldRound. Each of the three source GLB levels was converted to a compressed Godot ArrayMesh with named surfaces. The 512 px WebP maps come from the starter's Autumn and Winter textures. The water uses a shared normal map. Tiling UVs share space. Generate separate lightmap UVs for baked lighting.

The SDK copies in `meshes/` and `textures/` use the [Small Hours Free Commercial Asset License](../../../LICENSE.txt). Commercial games, videos and interactive applications are permitted. Standalone redistribution, asset-pack resale and repackaging are prohibited. The scripts and shaders use [MIT](../../../LICENSE.md). Downloads acquired through Fab retain their own terms.

[Interactive model viewer](https://small-hours-assets.vercel.app/fjordhold) · [12-design Fab starter](https://www.fab.com/listings/bb0f8a5e-dc4f-436f-ae4e-ea66a802ce4f) · [Complete 132-design kit](https://www.fab.com/listings/f0c04ff1-e26b-4dea-91df-ff860915a70a) · [ArtStation breakdown](https://www.artstation.com/artwork/EYbgE2)
