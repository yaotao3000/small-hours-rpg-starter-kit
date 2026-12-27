# 01 · Architecture and drop-in packs

## Follow a file from disk to the screen

```text
                packs/<download>/       ui_kit/       icons_64x64/
                     |                      |                |
        +------------+------------+         |                |
        | pack.json owns subtree  |         |                |
        | OR sorted raw scan      |         |                |
        +------------+------------+         |                |
                     v                      |                |
          SmallHoursPackRegistry ------ free manifest -------+
           |           |          |             |            |
       specs_file  icons_dir  sprites_dir    models[]    audio_dir
           v           v          v             v            v
      ThemeEngine  IconAtlas  SpriteAdapter   Stage3D   AudioDirector
           |           |          |             |            |
           +-----------+----------+-------------+------------+
                                  |
                      hub / standalone examples
                    dialogue ---> inventory ---> HUD
                                  |
                         user:// save snapshot

    Unity authoring               |          Unity player
    TXT or JSON -> TextureImporter -> ThemeDatabase -> uGUI Images
    PNG folder  -> TextureImporter -> IconCatalog   -> inventory HUD
    FBX + authored controller     -> Animator      -> semantic actions
    pack.json   -> JsonUtility     -> metadata      -> game asset resolver
```

The registry returns data. The caller owns instantiated nodes and decides when to release them. Query once when entering a screen. Neither the scanner nor the JSON parser belongs in a per-frame update. Images are loaded lazily. GLB imports happen in the editor, while scene instantiation happens on selection.

## File contract

Place a manifest beside the source files that it describes. This is a minimal portable model bundle. Use the file’s exact case. The [shipped two-model bundle](../packs/3d_dungeon_traps_v3_free/pack.json) illustrates the alternative `res://` path form.

```json
{
  "id": "training_dungeon",
  "title": "Training Dungeon",
  "version": "2.1.0",
  "kind": "model_3d",
  "models": [
    {"name": "Gate", "glb": "models/Gate.glb", "scale": 1.0, "triangles": 8400}
  ]
}
```

| Field | Type | Contract |
| --- | --- | --- |
| id | string | Required, nonblank. Give each pack a stable, unique ID. The scanner does not arbitrate duplicate IDs. |
| title | string | Required, nonblank display title. Localize this separately if necessary. |
| version | string | Required, nonblank. Prefer semantic versions. No automatic version comparison. |
| kind | string | Required. Five names below. Legacy `ui_2d` normalizes to `ui_theme`. |
| `preview_url` | string | Optional HTTPS link to a preview or free library. |
| `store_url` | string | Optional HTTPS link to a listing or related collection. |
| specs_file | path | Required for UI. Free TXT or Complete version 1 JSON. |
| ui_dir | path | Optional PNG base for TXT. Default is `ui_kit` beside the spec. Complete rows carry their own relative paths. |
| icons_dir | path | Required for icon sets. Optional on other manifests, including the free UI. |
| sprites_dir | path | Required for sprites. Store sheets, portraits or backdrops here. |
| audio_dir | path | Required for audio. WAV, Ogg Vorbis and MP3 are scanned. |
| scene | path | Optional example locator. The hub never executes a manifest-provided script. |
| models | array | Required and nonempty for model_3d. Fields below. |
| models[].name | string | Required nonblank picker label. |
| models[].glb | path | Required, ends in .glb. Use an imported PackedScene in Godot. |
| models[].scale | number | Optional positive factor, default 1.0. Write it explicitly. Unity treats a zero supplied by JsonUtility as missing. Godot rejects explicit zero. |
| models[].triangles | integer | Optional nonnegative display statistic. The SDK does not recount imported LODs. |

Both engines retain these URLs as metadata. The [Master Hub](../examples/godot4/06_master_sdk_hub/master_hub.gd) shows one link per row, preferring a recognized store URL and falling back to a recognized preview. Only destinations listed in `PACK_LINKS` can open, and only on activation. Omit both fields for a local pack. The Espresso row’s **More 3D ↗** leads to a separate character collection.

A path is either a forward-slash path relative to the manifest or an explicit `res://` path. Avoid parent traversal, absolute filesystem names and foreign URI schemes. Godot resolves paths during discovery. Unity retains the string for the project’s import pipeline. In Unity, a TextAsset is sufficient for metadata. The player still needs serialized references, Addressables or another resolver for actual models and clips.

### Valid documents for the remaining four kinds

Each line is one complete file. Put each in its own pack directory and keep the indicated files relative to it.

```jsonl
{"id":"inn","title":"Inn","version":"1.0","kind":"ui_theme","specs_file":"UI_9Slice_Specs.txt","ui_dir":"ui_kit","icons_dir":"icons_64x64"}
{"id":"loot","title":"Loot","version":"1.0","kind":"icon_set","icons_dir":"icons"}
{"id":"actors","title":"Actors","version":"1.0","kind":"sprites_2d","sprites_dir":"characters"}
{"id":"foley","title":"Foley","version":"1.0","kind":"audio_pack","audio_dir":"sounds"}
```

Only declare relevant fields. Unknown fields are not a portable extension mechanism. Godot validates structure before accepting a manifest. Missing art can pass this step. Check availability separately before displaying a purchase or download as ready.

```gdscript
func missing_models() -> PackedStringArray:
    var missing := PackedStringArray()
    for record in SmallHoursPackRegistry.discover_models():
        if not ResourceLoader.exists(record.glb, "PackedScene"):
            missing.append(record.glb)
    return missing
```

## Raw folders and precedence

The scan starts at [packs](../packs/), skips hidden files, Finder resource forks, symlinks and `__MACOSX`, and stops descending at a manifest. A malformed manifest suppresses guessing below that folder. Fix or remove the manifest before trying automatic discovery. Nested archive wrappers are fine. Distinct manifests must live in separate subtrees.

* The two recognized UI spec filenames create theme records. The JSON rows use `ui_themes/<theme>/<stem>.png`. A plain PNG has no intrinsic patch margins. Supply a spec for sliced UI.
* A directory name containing `icon`, a recognized resolution folder or a known category suggests an icon collection. Small square PNGs and SVGs also qualify heuristically unless the directory explicitly describes sprite art. Put ambiguous mixed artwork in separate folders. An explicit manifest is the durable solution.
* A GLB becomes a model record with unit scale. Other common art becomes sprite metadata. Texture directories and typical PBR suffixes are excluded from raw sprite guesses. Raw audio files are grouped by download folder.
* Generated records expose `asset_count`, a raw version string and a directory-derived ID. Declared model counts are manifest entries. UI counts include associated icons. A count is inventory information, not a decode test.

## Free → paid without edits to game code

| Upgrade | Files to install under a new folder in packs/ | Confirm after editor import and relaunch | Storefront / Preview |
| --- | --- | --- | --- |
| Free UI → Complete | UI_9Slice_Specs_Complete.json, ui_themes/ and optionally icons_64x64/ | Three selectors, 97 rows per skin. Complete overrides matching free cuts. | [Free UI](https://yaotao3000.itch.io/free-cozy-fantasy-rpg-ui-godot-unity) · [Lantern & Parchment](https://yaotao3000.itch.io/lantern-parchment-fantasy-rpg-ui) |
| 32 → 128 → larger icon libraries | icons_64x64/ or icons/128x128/01_weapons/ | Search a new stem. Duplicated stems share one logical ID. | [256-Icon Mega Bundle](https://itch.io/s/237689/256-hand-painted-rpg-icons-mega-bundle-4-packs) |
| Portrait or painted backdrop | portraits/ or backdrops/ with the same source names used by your loader | New sprites_2d record. Choose the desired file in your content mapping. | [2D catalog](https://yaotao3000.itch.io/) · [New Year 2027 2D & Indie Asset Sale](https://itch.io/s/249672/small-hours-new-year-2027-2d-indie-asset-sale-50-off) |
| Monster → additional heroes | GLBs inside a new folder | The stage picker gains entries with their own clip lists. | [4 Heroes & Bosses](https://yaotao3000.itch.io/animated-stylized-rpg-heroes-bosses-v2) · [Paladin & Lich](https://yaotao3000.itch.io/radiant-paladin-obsidian-lich-boss-v3) · [Free 360° previews](https://small-hours-assets.vercel.app/free) |
| Traps → modular environments | Separate GLBs or a model manifest listing every module | Inspect on stage, then instantiate modules on your world grid. | [8 Traps & Relics](https://yaotao3000.itch.io/animated-dungeon-traps-relics-v3) · [32-Piece Tavern](https://yaotao3000.itch.io/cozy-fantasy-tavern-alchemy-diorama-v2) |
| Silent project → audio | music/ and effects/ in an audio pack | Diagnostics shows sources. Bind the tracks to your game’s cues. | [Cozy Fantasy & RPG Game Music Vol. 1](https://yaotao3000.itch.io/cozy-fantasy-rpg-music-vol-1) |

These upgrades preserve integration code when IDs and gameplay contracts stay stable. An arbitrary folder cannot supply missing information such as a sheet’s cell size, an encounter’s combat cue or a lever’s target. Declare those choices in game data. For Unity, re-run the relevant import menu and assign the resulting asset in the Inspector if its folder changed.

### Exports and ownership

Include all resources used by dynamic lookups in the Godot export preset. Add non-resource filters for `*.json, *.txt` so packs, quest graphs and TXT specs are present in the PCK. Verify the export on a machine without the source tree. [Godot resource loading](https://docs.godotengine.org/en/stable/classes/class_resourceloader.html) requires an import for ordinary resource paths. A ZIP dropped beside an already exported executable does not invoke the editor importer.

Keep paid sources in a private checkout or an ignored local directory. Review the archive file list before publishing. The [license](../LICENSE.txt) separates code, starter assets and fonts.

[Contents](00-HANDBOOK-INDEX.md) · [Next chapter](02-2D-UI-NINE-SLICE-AND-THEMING.md)
