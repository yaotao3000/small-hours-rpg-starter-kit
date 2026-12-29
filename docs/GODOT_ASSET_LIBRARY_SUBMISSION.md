# Godot Asset Library submission · Small Hours SDK 2.2.0

Sign in and open [Submit Asset](https://godotengine.org/asset-library/asset/submit).
Select **Custom** so the installer receives only the MIT add-on. The full
repository includes a separate example project and artwork with its own license.

| Form field | Value |
| --- | --- |
| Asset Name | Small Hours SDK – PBR Mood Switcher, Distance LOD and RPG Counter |
| Category | Addons → Tools |
| License | MIT |
| Repository host | Custom |
| Repository URL | `https://github.com/yaotao3000/small-hours-rpg-starter-kit` |
| Issues URL | `https://github.com/yaotao3000/small-hours-rpg-starter-kit/issues` |
| Minimum Godot version | 4.7 |
| Asset Version | 2.2.0 |
| Download Commit/URL | `https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/download/v2.2.0/small-hours-godot-addon-v2.2.0.zip` |
| Icon URL | `https://raw.githubusercontent.com/yaotao3000/small-hours-rpg-starter-kit/v2.2.0/docs/media/small-hours-logo.png` |
| Add preview | Leave all three optional previews disabled. |

## Description

```text
Small Hours SDK adds two nodes for Godot 4.7 and later.

SmallHoursLODAndMood switches two preloaded materials on a detailed mesh and an optional lower-detail mesh. It uses Godot visibility ranges for distance switching and far culling, with no per-frame script.

SmallHoursItemCount displays a stack count in a Label. Set the number directly or bind the optional Small Hours inventory model to follow item use, additions and save restores.

Enable Small Hours SDK under Project Settings > Plugins, then add either node. The included README has a minimal example. The MIT download contains only the add-on. Supply your own meshes and materials. No autoloads, external services or other packages are required.
```

## Check before submitting

- The [release archive](https://github.com/yaotao3000/small-hours-rpg-starter-kit/releases/download/v2.2.0/small-hours-godot-addon-v2.2.0.zip) starts at `addons/small_hours_sdk/`. Keep that path when installing.
- The [512 × 512 PNG](https://raw.githubusercontent.com/yaotao3000/small-hours-rpg-starter-kit/v2.2.0/docs/media/small-hours-logo.png) identifies the studio. The add-on ships its [MIT license](../addons/small_hours_sdk/LICENSE) and [usage guide](../addons/small_hours_sdk/README.md).
- In an empty project, enable the plugin, add the two nodes and try the guide. The [integration test](../verification/test_addon.gd) also runs with the optional inventory adapter installed.
- Review the [official submission guidelines](https://docs.godotengine.org/en/latest/community/asset_library/submitting_to_assetlib.html). Submission and moderation are separate from publishing a GitHub release.
