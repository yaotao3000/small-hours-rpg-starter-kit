# 07 · Troubleshooting and FAQ

## Isolate the failure first

Reproduce on the [starter project](../project.godot) before changing import settings. Record the engine version, renderer, platform, pack ID, source filename, active theme and exact steps. Compare the failing scene with the same numbered scene run directly via F6. If only your game fails, compare local theme overrides, camera ownership and active input focus before replacing art.

| Symptom | First observation | Next action |
| --- | --- | --- |
| Unknown SmallHours class | Does the project root contain sdk/godot4? | Open the root project and wait for script registration. In CI run a clean import before the test script. |
| Pack absent | Does the drawer list its ID? | Look for malformed JSON, an ancestor manifest, a hidden directory or a different filename case. |
| Pack present, empty art | Does ResourceLoader.exists return true? | Check each resolved path, wait for editor import, then reopen the tab. |
| Icons disappear on clearing search | Compare search_icons("") with list_icons() | Use the v2 atlas and reset pagination to zero after a filter change. |
| Theme present, unchanged control | Inspect local overrides | Remove the local override or update it from the selected theme. |
| Slider has a thumb but no rail | Inspect style minimum height | Preserve a positive HSlider rail height. The default SDK rail is 18 px. |
| Model loads with zero clips | Inspect the scene for AnimationPlayer | Static espresso is expected. For a rig, enable animation import and check the clip list. |
| Stage responds in the wrong panel | Verify viewport worlds | Give each SubViewport its own World3D and route mouse events through its container. |
| Unity menu is missing | Check the first Console compile error | Preserve the Editor directory, install uGUI and remove duplicate v1 class files. |
| Saving fails on device | Check parent folder, free space and platform support | Use user:// or persistentDataPath. Handle errors and keep the last valid snapshot. |

## Discovery, macOS and export

**Why did a ZIP appear twice?** Archives sometimes contain wrapper folders and a second copy of the same art under an example game. Extract only the resource directories and matching metadata. Copying an entire second Godot project can introduce colliding global class names and imported UIDs. The registry ignores `._` sidecars and `__MACOSX`, but engine importers can encounter them before the registry runs.

On macOS list metadata before repacking. Run this from the project root. The second command produces a new review archive in the parent directory without deleting any source file.

```sh
find packs \( -name '._*' -o -name '.DS_Store' -o -name '__MACOSX' \) -print
COPYFILE_DISABLE=1 zip -qr ../packs-review.zip packs -x '*/._*' '*/.DS_Store' '*/__MACOSX/*'
```

Never distribute that archive without checking which assets it includes. Do not blanket-delete `.import` sidecars. They encode project decisions such as the GLB texture handling mode. Local `.godot/` cache data is rebuildable with the editor closed. Keep script UIDs under version control.

**Why does discovery work in the editor but fail in a PCK?** Include all dynamically loaded resources in the export and explicitly include TXT and JSON data files. Use the same case for folder, manifest and paths even on a case-insensitive workstation. Avoid inferring icon size from raw PNG data in exports. Use size-named directories or an explicit manifest.

**Can a downloaded folder contain code?** Review it before opening the project. Limit ordinary content updates to expected art and data files. A registry path check cannot audit arbitrary scripts, editor plugins or imported scenes in a project.

## UI and 2D art

**My corners blur or stretch.** Compare the imported size with the [pixel table](02-2D-UI-NINE-SLICE-AND-THEMING.md). A 1320 px dialogue box downsized to 1024 invalidates the source margins. Preserve the canvas, set the Unity importer’s maximum size to at least 2048 and disable non-power-of-two scaling. Use Full Rect and Sliced with Fill Center. Inspect at native resolution before diagnosing a fractional scale issue. In Godot verify the texture margins, then inspect container padding separately.

**My bottom ornament moved to the top in Unity.** Try an asymmetric test sprite. Source L/T/R/B (4,7,12,19) must become `new Vector4(4,19,12,7)`. The inspector shows names. The serialized vector packs bottom second. Reimport once after changing the vector.

**All my buttons still use one skin.** Confirm exactly one Complete spec was imported and the generated database is assigned. For sprite transitions, use `button_gold_normal` as the key with Button and Image on the same object. Inspector tint, a persistent overrideSprite and local Godot style overrides can mask the new source.

**Pixel seams appear while moving.** Check the camera transform at the final display scale. Whole-number sprite coordinates can become fractional screen pixels through a scaled parent. Use nearest filtering for pixel art, integer scaling where possible, and isolated atlas regions with extrusion for filtered sheets. Transparent gutters in a packed sheet require explicit offsets.

## 3D rendering and animation

**A Unity material is bright pink.** Check that URP is installed and active at the selected Quality level. Create a new Lit test material and apply it to one mesh. If that works, repair the original shader or convert a copy of the affected materials and reassign the maps. If even the test material fails, inspect shader compilation messages and render-pipeline assets. Back up customized shaders before bulk conversion.

**The model looks metallic everywhere.** Check the red channel of the Unity Metallic map. A glTF ORM image stores AO there, which is often near white. Repack from the source using the [conversion table](04-3D-PBR-RIGGING-AND-ANIMATION.md). Disable sRGB and preserve alpha on the data texture. A missing occlusion texture warrants a neutral white channel. Smoothness should be the inverse of roughness.

**GLB textures appeared next to the scene.** Extraction is an import option. The starter’s five GLBs keep embedded maps in their imported scenes. For loose textures use Extract Textures when you need to change compression or edit maps individually. Reimport and check dependencies before removing extracted files. A GLB can also point to external files. Keep those exact relative paths when moving it.

**An attack button does nothing.** In Godot log the result of load_model, then try play_clip with one returned key. In Unity inspect the Animator layer, full state path and current controller. A Trigger must exist with that exact type. The helper never creates Animator states. For a slime or chest, restore Generic rig import if a humanoid conversion removed nonhuman tracks.

**The trap animation ended, yet it still says fired.** Logical state is intentionally latched. Issue another trigger to rearm or call it from a game timer. Do not rearm merely because the mesh retracted if the area is meant to stay safe.

## Persistence, audio and distribution

**Why did a corrupt save leave my character unchanged?** Validation happens before replacement. Report the returned Godot Error or Unity false result, preserve the suspect file and offer recovery from backup. Avoid writing a fresh empty inventory over a damaged save. The quickstart’s SaveGame is explicit. A production save manager should distinguish a missing file from failed validation and serialize access to each slot.

**Why is the director silent?** First assign an imported clip and check bus mute, output group, listener and stream loop settings. A null cue is a supported no-op. A music request during a fade waits until both decks are available again. Check the selected stream before increasing gain.

**May I ship a commercial game?** The included [license](../LICENSE.txt) permits personal and commercial games, videos and interactive applications using the starter assets. Attribution for those starter assets is optional. Standalone redistribution, repackaging or resale of starter art as an asset pack, template or NFT is prohibited. Keep the [MIT notice](../sdk/LICENSE) with copies or substantial portions of the code. Fonts retain their own [OFL notices](../fonts/). Paid products and third-party audio retain their separate terms. For a public template, distribute your own licensed assets or point users to the original source.

For a paid pack, find its listing through the [Brand Hub](https://small-hours-assets.vercel.app/) or [itch.io](https://yaotao3000.itch.io/) and check the license included with your download.

**What was AI-assisted?** The starter’s tavern backdrop, portraits and painted icons were generated with AI image tools and refined with Python/Pillow. The models were made in Blender using AI-assisted Python sculpting and rigging scripts with Cycles high-to-low baking. The v2 code and handbook were also produced with AI assistance. The README screenshots are captures of running Godot scenes. Keep production disclosures accurate when combining these assets with new work.

**What exactly is verified?** Godot verification exercises Metal Forward+ on the stated test machine. The source includes [runtime checks](../verification/run_sdk_tests.gd) and [static checks](../verification/check_sdk.py). A C# syntax check does not exercise Unity importers, platform file replacement, Animator graphs or your materials. Before shipping, run both menu tools in a disposable project, inspect border vectors, enter Play mode, test saving twice and reload the player build.

[Contents](00-HANDBOOK-INDEX.md) · [Project overview](../README.md)
