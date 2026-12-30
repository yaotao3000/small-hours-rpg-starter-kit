# PSX 1996 · Godot 4 & Unity 6 URP

Three independent material switches for opaque 3D meshes. Move the camera past the striped lighthouse, then follow the white markings down the pier. The scene builds its own geometry and texture in memory. No art downloads, add-ons or renderer features are required.

| Modern PBR · all off | PSX 1996 · all on |
| --- | --- |
| [![Smooth lighthouse and perspective-correct pier](comparison/before.png)](comparison/before.png) | [![Snapped lighthouse with bent pier markings and ordered dither](comparison/after.png)](comparison/after.png) |

Both images use the same Godot camera pose and lighting. Open either at full size to see the Bayer cells.

| Key | Effect | What to watch |
| --- | --- | --- |
| **V** | Vertex snap | The flag and handrail step between projected grid points. |
| **A** | Affine UVs | Painted lines bend along the two triangles of the pier. Use a perspective camera. |
| **D** | 4×4 Bayer dither | A repeating threshold pattern breaks up color bands on the water and tower. |

## Godot 4 · run Signal Point

1. Open [godot4/project.godot](godot4/project.godot) in Godot 4.7.1 and press **F5**. All three effects start on. Press **V**, **A**, **D** once each for the baseline, then add them back one at a time.
2. For an existing project, copy only [psx1996_retro.gdshader](godot4/psx1996_retro.gdshader) into your project. On a MeshInstance3D, set Material Override to a new ShaderMaterial and assign the shader.
3. Set **Base Map** to an albedo texture, or use **Tint** alone. Add a light. The keyboard controls live in [demo.gd](godot4/demo.gd). In another scene, use the Inspector or call `material.set_shader_parameter("affine_uv", false)`.

From this directory, launch silently with `godot --audio-driver Dummy --path godot4`. For a boot check, run `godot --headless --audio-driver Dummy --path godot4 --quit-after 5`. A GPU renderer is required for visual comparisons.

## Unity 6 · Universal Render Pipeline

1. In a Universal 3D project, copy [SmallHours_PSX1996_URP.shader](unity6/SmallHours_PSX1996_URP.shader) and, optionally, [PSX1996ToggleDemo.cs](unity6/PSX1996ToggleDemo.cs) into `Assets/`. The shader uses the URP libraries included with the project.
2. Create a material with **Small Hours → PSX 1996 URP**. Assign a checkerboard or striped texture to **Albedo**. Use Point filtering on the texture for hard texel edges. Set Tiling to (1, 5) for several repeats.
3. Assign the material to a plane with a directional light. Look along the plane from a low angle with a perspective camera. A long quad shows stronger warping than a subdivided plane.
4. Attach **PSX1996ToggleDemo** to the same GameObject as its Renderer. Enter Play mode and focus the Game view. V, A and D work with the project’s Input System or legacy Input Manager. With both enabled the script uses the Input System.

**The optional Unity demo pauses the global AudioListener and sets its volume to zero while enabled.** The last demo to disable restores the prior settings. The component also restores the renderer’s previous material property block. Use a single-material renderer and avoid other property-block writers on that renderer during the demo. For silent batch checks pass `-noaudio`. The shader alone never changes audio settings.

## Tuning and limits

The default grid is 180 rows high with a width derived from the viewport aspect ratio. Signal Point uses **144 rows**, **6 RGB steps** and **2-pixel dither cells** to make differences visible. A step count of 31 gives 32 possible values per channel. Dithering quantizes albedo before lighting. Other materials, UI and the sky are unaffected.

Snap changes projected X and Y while preserving clip depth. Affine mode interpolates UV times clip W alongside W and divides in the fragment stage. Long triangles exaggerate the result. If a surface folds near the camera, subdivide it or disable affine mode on that material.

Godot uses its spatial lighting model. Unity uses a single opaque forward pass with main-light diffuse and ambient probes. It omits additional lights, transparency, shadow passes and shadow sampling. The two engines will light the same texture differently. Verified on Apple Metal with Godot 4.7.1 and Unity 6000.3.30f1, URP 17.3.0.

## License and more examples

The shader pack, demo code and comparison images in this directory are available under the [MIT License](LICENSE). Keep the notice when redistributing. External art and music have separate terms.

Find the **ARCADE '89** and **Lighthouse Point 1996** PSX Free Starters on [Small Hours on itch.io](https://yaotao3000.itch.io). See the [free browser tools](https://small-hours-assets.vercel.app/guides#free-tools) and the [Small Hours RPG Starter Kit](https://github.com/yaotao3000/small-hours-rpg-starter-kit).
