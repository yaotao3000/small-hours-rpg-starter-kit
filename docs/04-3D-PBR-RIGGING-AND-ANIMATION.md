# 04 · Models, PBR, rigs and animation

## Choose the right source

The repository ships five GLBs with embedded maps. Godot imports them as PackedScenes. For a Unity 6.3 project using URP 17.3, start with the FBX and loose maps from your separate engine distribution or use a glTF importer compatible with that project. The C# Animator component expects an already imported rig and a RuntimeAnimatorController. The Unity adapter does not implement a GLB decoder.

For rig tests try [4 Heroes & Bosses v3.0](https://yaotao3000.itch.io/animated-stylized-rpg-heroes-bosses-v2) or [Paladin & Lich v3.0](https://yaotao3000.itch.io/radiant-paladin-obsidian-lich-boss-v3). For props and scale see [8 Dungeon Traps & Relics v3.0](https://yaotao3000.itch.io/animated-dungeon-traps-relics-v3), the [32-Piece Tavern v2.1](https://yaotao3000.itch.io/cozy-fantasy-tavern-alchemy-diorama-v2), [Fab](https://www.fab.com/sellers/Small%20Hours) or [CGTrader](https://www.cgtrader.com/designers/jamesyao64).

| Setting | Godot 4.7 Forward+ | Unity 6 URP 17.3 setup |
| --- | --- | --- |
| Geometry | GLB scene, root scale 1, tangents enabled | FBX Model, check units with a 1 m cube, import normals and calculate tangents if absent |
| Color textures | Embedded base color and emission | Base Map and Emission in sRGB, enable emission when present |
| Normal | Use imported normal or assign to Normal Map | Texture Type Normal map, then assign in Lit |
| Data masks | ORM material or separated StandardMaterial3D channels | Linear import, sRGB off, preserve input alpha, Alpha Is Transparency off |
| Skeleton | Keep named skins, import animation, inspect Skeleton3D | Humanoid on compatible bipeds, Generic on nonhuman rigs and traps |
| Render pipeline | Studio world uses ACES and key, fill and rim lights | Assign a URP asset in Graphics and applicable Quality levels, choose Universal Render Pipeline/Lit |
| Scale | Inspect at original scene scale before applying a display multiplier | Match scene meters. Avoid compensating for a scale error on each bone. |

The five Godot import sidecars set embedded image handling to 3. Godot keeps lossless textures in the imported scene. Mode 1 extracts editable files. Mode 2 uses Basis Universal. Compare these choices in the [Godot GLTFState reference](https://docs.godotengine.org/en/stable/classes/class_gltfstate.html). Retaining full-resolution maps costs memory. Profile a representative encounter with several instances before choosing a mobile budget.

## ORM to MetallicSmoothness

The material uses numbers sampled from each channel. A visually plausible thumbnail can still encode the wrong numbers. A source roughness of 0.8 means a Unity smoothness of 0.2. Inverting after an sRGB conversion produces the wrong highlight.

| Quantity | glTF / Godot ORM | Unity Lit packed mask | 8-bit operation |
| --- | --- | --- | --- |
| Ambient occlusion | R | G in Occlusion Map | G = source R |
| Roughness | G | Used to derive smoothness | A = 255 − source G |
| Metalness | B | R in Metallic Map | R = source B |
| Smoothness | Derived | A in Metallic Map | Set smoothness source to metallic alpha |
| Unused | A varies by exporter | B | Set B = 0 unless a custom shader needs it |

Use the packed map in **both** Metallic Map and Occlusion Map. Choose metallic workflow, a smoothness multiplier of 1 for comparison and an occlusion strength of 1. A separate MetallicRoughness image may have no baked AO. In that case supply white occlusion or the actual separate map. Keep the normal map separate. Check the reference layouts in [Unity’s packed texture guide](https://docs.unity.com/en-us/engine/6000.0/manual/materials-and-shaders/built-in/shaders-in-universalrp/channel-packed-texture) and [Godot ORMMaterial3D](https://docs.godotengine.org/en/stable/classes/class_ormmaterial3d.html).

This editor-side pixel conversion takes a decoded **linear** Color32 sample. Apply it to a copy. For an input (200, 64, 255, 255), the output is (255, 200, 0, 191).

```csharp
public static UnityEngine.Color32 PackForLit(UnityEngine.Color32 orm)
{
    return new UnityEngine.Color32(orm.b, orm.r, 0, (byte)(255 - orm.g));
}
```

Rotate a hard key across the surface. A polished brass edge should tighten the highlight while cloth stays broad. If dents appear raised, check the exporter’s normal convention with one known test groove before flipping green. Avoid double inversion on textures already converted by an importer.

## A concrete 19-bone biped mapping

The Goblin skin has 24 joints. The following 19 form a useful humanoid mapping. This is a project mapping, not a claim about Unity’s minimum required count. Names in the source column are case-sensitive.

| Count | Source | Human mapping |
| ---: | --- | --- |
| 5 | Hips, Spine, Chest, Neck, Head | Hips → Spine → Chest → Neck → Head |
| 4 | LeftShoulder, LeftUpperArm, LeftLowerArm, LeftHand | Left shoulder, upper arm, forearm, hand |
| 4 | RightShoulder, RightUpperArm, RightLowerArm, RightHand | Right shoulder, upper arm, forearm, hand |
| 3 | LeftUpperLeg, LeftLowerLeg, LeftFoot | Left thigh, calf, foot |
| 3 | RightUpperLeg, RightLowerLeg, RightFoot | Right thigh, calf, foot |

Keep Root as the motion parent. LeftEar, RightEar, Cleaver and Shield stay auxiliary transforms. On Unity’s Rig tab select Humanoid → Create From This Model → Apply → Configure. Verify limb sides manually. Check shoulder direction and knee bends in the pose view. Use Pose → Enforce T-Pose when appropriate and apply. Follow the [Unity avatar configuration guide](https://docs.unity3d.com/6000.0/Documentation/Manual/ConfiguringtheAvatar.html) for failed automatic matches. A green avatar alone cannot confirm a convincing grip. Preview the attack and look for sliding weapons and mirrored wrists.

In Godot’s advanced import settings, select the Skeleton3D, use a BoneMap with SkeletonProfileHumanoid for a compatible retarget and inspect rest poses before saving a remap. Test root orientation and global scale on a second compatible skeleton. Keep the ten-joint slime on its own rig. Its skirt and crown have no useful biped counterparts. Preserve the native tracks on the two-joint mechanical actors.

## Load and drive a stage

Attach this to an empty Node3D scene with no competing WorldEnvironment. The stage requires tree membership before load so global transforms and viewport dimensions are available.

```gdscript
extends Node3D
var stage := SmallHoursStage3D.new()

func _ready() -> void:
    add_child(stage)
    for model in SmallHoursPackRegistry.discover_models():
        if model.pack_id == "3d_goblin_raider_v3_free":
            var clips := stage.load_model(model.glb, model.get("scale", 1.0))
            print(clips)
            stage.set_lighting("moon")
            stage.play_semantic("attack")
            break
```

The stage transforms mesh-local AABBs into stage space, merges them, offsets the instance to center X/Z and ground Y, then fits a sphere to the narrower camera angle. A large weapon can widen the rest bounds. Animated extremes can leave that sphere. Zoom out for a particularly wide swing. For several simultaneous stages set each SubViewport’s own_world_3d to true. Drag or scroll within the viewport and use reset_camera to restore the view.

| Exhibit | Triangles from manifest | Source clip names |
| --- | ---: | --- |
| Goblin Raider v3 | 24,334 | Cleaver_Slash, Death_Fall, Hit_React, Idle_Crouch, Run_Scramble, Victory_Taunt |
| Emerald Slime King v3 | 24,784 | Crown_Slam_Attack, Death_Melt, Hit_Squish, Hop_Loop, Idle_Wobble |
| Royal Treasure Chest v3 | 11,900 | Idle_Closed, Open_Loot |
| Floor Spike Trap v3 | 10,676 | Idle_Armed, Trigger_SpikeStrike |
| Vintage Espresso Machine v2.1 | 15,432 | Static. An empty list is expected. |

Godot may strip loop suffixes while importing. Use returned clip keys for exact playback and `play_semantic("move")` for a hop or run. In Unity make a state for each imported clip and enter paths such as `Base Layer.Cleaver_Slash` in stateNames. The controller checks the layer and calls CrossFadeInFixedTime. For transition graphs use TriggerParameter with the exact Trigger name. A clip name and an Animator trigger name are separate identifiers.

A chest starts closed and toggles open then closed. Spikes start armed and toggle fired then armed. These are logical states. The strike animation may retract while the trap remains spent. Drive damage from a deliberate hit window in gameplay, never from a preview button. A lever accepts open/pull and close/idle aliases. Listen to state_changed to connect it to a door.

## In-place motion and 2.0 m modules

Pick a single owner for translation. For an in-place run, move the CharacterBody3D or Unity character controller, disable Apply Root Motion in Unity and verify the imported clip’s root stays centered over multiple loops. If the original take translates, bake horizontal root translation into pose for a compatible Unity clip or export an in-place take. For authored root motion, integrate that delta exactly once. Compare stride distance per loop with movement speed multiplied by clip length.

Place modular pieces with their **authored** origins. The showroom recenters a preview and should stay out of the level placement path. On a 2 m grid, snap X/Z while preserving authored elevation. Use quarter turns for rectangular doorways.

```gdscript
func place_module(piece: Node3D, world_point: Vector3, turns: int) -> void:
    piece.global_position = Vector3(snappedf(world_point.x, 2.0),
        world_point.y, snappedf(world_point.z, 2.0))
    piece.rotation.y = posmod(turns, 4) * PI * 0.5
```

Parent the piece before calling this helper. Confirm the parent has unit scale. Inspect two neighboring modules face-to-face and rotated by 90° for light leaks or colliders crossing a doorway.

[Contents](00-HANDBOOK-INDEX.md) · [Next chapter](05-AUDIO-ADAPTIVE-MUSIC-AND-SFX.md)
