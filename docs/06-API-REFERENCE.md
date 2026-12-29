# 06 · API reference

## Godot 4.7

The following declarations use the source’s argument names and defaults. A static method may be called on the named class. Use `.new()` for stateful objects. Add nodes to a running tree before loading models or starting playback. The SDK registers global classes through Godot’s project scan, so no autoload is required.

### [SmallHoursPackRegistry](../sdk/godot4/pack_registry.gd) · RefCounted

PACKS_ROOT is `res://packs`. FIELDS maps the four non-model kinds to their required locator. IMAGES and AUDIO contain lowercase extension filters. Discovery returns fresh records sorted by id. A model record gains pack_id. See [schema and path handling](01-ARCHITECTURE-AND-DROP-IN-PACKS.md).

| Declaration | Behavior |
| --- | --- |
| `static func validate_manifest(dict: Dictionary) -> bool` | Return true for structurally valid records, independent of file availability. v1 ui_2d is normalized on read so old buyers can keep their original manifest. |
| `static func files_under(folder: String, extensions: Array = []) -> PackedStringArray` | Return sorted source paths, ignoring Finder forks, symlink loops and import sidecars. Exported projects can retain only .import remaps, so recover their source names. |
| `static func discover_all(root: String = PACKS_ROOT) -> Array[Dictionary]` | Return every declared pack and each family of loose assets under root. Multiple asset types may share a download. Never infer sprites from PBR maps. |
| `static func get_packs_by_kind(kind: String) -> Array[Dictionary]` | Filter by canonical family name. Unknown kinds return an empty typed array. |
| `static func discover_models() -> Array[Dictionary]` | Flatten model lists and preserve the owning pack ID for attribution. |
| `static func discover_icon_dirs() -> PackedStringArray` | Include UI bundles with an embedded icon collection as well as standalone sets. |
| `static func discover_ui_themes() -> Array[Dictionary]` | Return spec-bearing packs. One Complete file can describe several visual themes. |

### [SmallHoursThemeEngine](../sdk/godot4/theme_engine.gd) · RefCounted

DEFAULT is `lantern_walnut`. Construction runs refresh. Read `specs[id][stem]` for path, size (Vector2i) and margins (Vector4i). Parsing additional records invalidates the two resource caches. Existing controls keep old resources until the next assignment.

| Declaration | Behavior |
| --- | --- |
| `func refresh() -> void` | Rebuild metadata, giving Complete records priority over the free starter. |
| `func parse_specs(path: String, ui_dir := "") -> int` | Read the documented TXT columns or version-one Complete JSON. Return accepted row count. ui_dir locates the free PNGs. Complete paths are relative to the manifest itself. |
| `func style(stem: String, theme_id := DEFAULT) -> StyleBoxTexture` | Return a shared style for stem and theme, or null for unavailable artwork. Duplicate before editing. Content padding is separate from the source texture cuts. |
| `func build_theme(theme_id := DEFAULT) -> Theme` | Return a cached inheritable Theme. Missing optional parts fall back to Godot defaults. |
| `func apply_theme_to_tree(root: Control, theme_id: String) -> bool` | Apply in one assignment so children with local overrides keep them. False leaves root intact. |

### [SmallHoursIconAtlas](../sdk/godot4/icon_atlas.gd) · RefCounted

Construction indexes the root icons and discovered directories. Set `theme_id` before building frames. The atlas pins requested textures for its lifetime. Keep a shared instance for a screen and release it when its assets can be evicted.

| Declaration | Behavior |
| --- | --- |
| `func index_dir(folder: String) -> void` | Merge a flat or nested directory. Later records override only the same pixel size. |
| `func get_icon(icon_id: String, preferred_size := 64) -> Texture2D` | Prefer exact pixels, then the smallest larger variant, then the largest smaller one. Unknown IDs return null so a caller may substitute a game-specific placeholder. |
| `func list_icons(category := "") -> PackedStringArray` | Return sorted IDs. category matches the nearest non-resolution folder. |
| `func search_icons(query: String) -> PackedStringArray` | Case-insensitive substring search. Spaces also match underscores in filenames. |
| `func build_rarity_slot(icon_id: String, rarity := "normal") -> TextureRect` | Return an unparented 88 px slot with a centered 64 px image and 12 px gutters. Decorative children ignore mouse input so an enclosing button owns the hit area. |

### [SmallHoursSpriteAdapter](../sdk/godot4/sprite_sheet_adapter.gd) · RefCounted

These static functions never mutate the source texture. The caller owns detached Controls and SpriteFrames. The backdrop helper parents its layers immediately. Use [chapter 03](03-ICONS-SPRITES-AND-2D-ART-PIPELINE.md) to choose the right filter and cell geometry.

| Declaration | Behavior |
| --- | --- |
| `static func slice_grid(tex: Texture2D, cell_size: Vector2i) -> Array[AtlasTexture]` | Cut whole cells in row-major order. Partial edges are ignored, invalid cells give []. |
| `static func build_sprite_frames(tex: Texture2D, cell_size: Vector2i, fps := 12.0, anim_name := "idle") -> SpriteFrames` | Return a looping animation with no extra default track. Invalid fps becomes 1. |
| `static func apply_filter(target: CanvasItem, tex: Texture2D, pixel_art: Variant = null) -> void` | Set sampling on the drawing node. An explicit bool overrides the filename heuristic. Linear interpolates painted gradients, nearest keeps pixel silhouettes intact. |
| `static func frame_portrait(tex: Texture2D, frame_tex: Texture2D, pixel_art: Variant = null) -> Control` | Return a 224 px square with a circular masked 184 px portrait beneath the rim. Anchor fractions preserve the opening as the parent is resized. |
| `static func setup_parallax_backdrop(parent: Node, textures: Array[Texture2D], pixel_art: Variant = null) -> Array[Parallax2D]` | Add far-to-near, horizontally repeating layers at world origin. Return handles for scroll_offset or autoscroll. An active Camera2D drives the relative scroll speeds. |

### [SmallHoursInventoryModel](../sdk/godot4/inventory_model.gd) · RefCounted

Treat counts, equipment and definitions as read-only snapshots from the UI. A stack can reach zero, retaining the item definition for restocking. SLOTS are helm, weapon, shield, armor, ring and boots. STATS are attack, guard and magic. HP and MP start at 62 and 48 and cap at 100 and 80. XP and gold start at zero. LIMIT is 2,147,483,647 per quantity or balance. A loaded state emits restored once.

| Declaration | Behavior |
| --- | --- |
| `signal item_added(id: String, quantity: int)` | A stack grew by quantity. Query counts[id] for its new total. |
| `signal item_used(id: String)` | One consumable was spent and the vitals have already changed. |
| `signal equipment_changed(slot: String, id: String)` | The named slot now points to id, or an empty string after removal. |
| `signal gold_changed(total: int)` | The new balance, including zero. |
| `signal restored` | A complete validated snapshot replaced the previous state. Rebuild UI once. |
| `func can_add(id: String, quantity := 1, definition := {}) -> bool` | Validate a proposed addition without mutation. Empty definitions preserve existing data. |
| `func add_item(id: String, quantity := 1, definition := {}) -> bool` | Stack quantity or create an item with effects/gear stats. Return false on conflicts. |
| `func change_gold(delta: int) -> bool` | Spend or earn delta. Reject overdrafts and overflow instead of losing currency. |
| `func use_item(id: String) -> bool` | Apply one stack effect. Do not waste a potion at full health or consume equipment. |
| `func equip(id: String) -> bool` | Equip a known item in its declared slot, replacing the previous reference. |
| `func unequip(slot: String) -> bool` | Remove only the slot reference. Return false when already empty. |
| `func stats() -> Dictionary` | Return a fresh dictionary with attack, guard and magic summed across all six slots. |
| `func save_to_file(path: String) -> Error` | Write a sibling temporary file and replace on success. Same-volume rename avoids exposing a half-written save. Return the OS error so callers can report disk failure. |
| `func load_from_file(path: String) -> Error` | Validate the entire save, including every gear reference, before swapping state. Return ERR_INVALID_DATA on corruption without modifying the active character. |

### [SmallHoursDialogueQuest](../sdk/godot4/dialogue_quest_system.gd) · RefCounted

Construct with `SmallHoursDialogueQuest.new(bag)` or omit the bag for an isolated inventory. Read inventory, current, flags and quests. Set a Boolean entry in flags before entering a line to unlock an external prerequisite. The index for choose belongs to the most recent labels array. A successful load resets journal and flags. Calling start preserves both.

| Declaration | Behavior |
| --- | --- |
| `signal dialogue_line_shown(id: String, text: String, labels: PackedStringArray)` | Current line ID, localized display text and the currently unlocked choice labels. |
| `signal choice_selected(id: String, index: int)` | The previous line ID and zero-based index in the displayed choices. |
| `signal quest_started(id: String)` | A quest entered the active journal. |
| `signal quest_updated(id: String, state: String)` | Journal progress after a transition, either active or completed. |
| `signal quest_completed(id: String)` | Emitted once per quest after its inventory rewards have been delivered. |
| `func load_graph(path: String) -> bool` | Reject broken edges, unknown quest IDs and invalid reward amounts before play. A successful load starts a fresh journal and preserves the attached inventory. |
| `func start() -> bool` | Begin or revisit the entry line. Existing rewards and flags survive revisits. |
| `func choose(index: int) -> bool` | Resolve a displayed index. Reject reentrant clicks and check reward capacity before committing so a full wallet cannot lose the player's quest. |

### [SmallHoursStage3D](../sdk/godot4/stage_3d_controller.gd) · Node3D

The stage owns its active instance and imported players. A second successful load releases the first model. A missing file returns an empty clip list and preserves the previous instance. A valid static scene also returns an empty list. To distinguish them, check ResourceLoader.exists first. ALIASES defines the priority of semantic tokens.

| Declaration | Behavior |
| --- | --- |
| `func set_lighting(preset: String) -> void` | Set studio, ember or moon light temperatures without replacing the scene. |
| `func load_model(glb_path: String, model_scale: float = 1.0) -> PackedStringArray` | Instantiate a GLB, center the union of mesh bounds, and return exact clip names. A missing scene leaves the previous exhibit intact. A static model has no clips. |
| `func play_clip(clip_name: String, repeat := false) -> bool` | Play an exact animation key. Loop locomotion only, without editing shared resources. Manual replay also works for a one-shot that has just reached its last frame. |
| `func play_semantic(action: String) -> bool` | Match semantic aliases against imported clip names. False means the rig lacks that action. |
| `func set_wireframe(enabled: bool) -> void` | Use an instance-only material for mesh inspection. Restore any author overrides exactly. |
| `func reset_camera() -> void` | Restore a three-quarter view with a shallow downward tilt. |

### [TrapTriggerNode](../sdk/godot4/trap_trigger_node.gd) · Node

Use one instance per prop, separate from the target stage. Valid kinds are chest, spikes and lever. Read state to initialize your button after configure. Input dispatch is owned by the game.

| Declaration | Behavior |
| --- | --- |
| `signal state_changed(state: String)` | Current logical state after a valid input, independent of animation length. |
| `func configure(stage: SmallHoursStage3D, kind: String) -> void` | Bind a loaded stage as chest, spikes or lever. Spikes begin armed. |
| `func trigger() -> String` | Toggle chest/lever, or alternate strike and rearm. Return the resulting state. |

### [SmallHoursAudioDirector](../sdk/godot4/audio_director.gd) · Node

Before adding this Node, configure pool_size (default 8), music_bus (Music) and sfx_bus (SFX). Use gains for metering or testing, with x outgoing and y incoming. Read [chapter 05](05-AUDIO-ADAPTIVE-MUSIC-AND-SFX.md) for interruption behavior.

| Declaration | Behavior |
| --- | --- |
| `static func gains(t: float) -> Vector2` | Return linear outgoing/incoming gains for a normalized time. Their squares sum to one. |
| `func crossfade_to(stream: AudioStream, duration := 1.2) -> void` | Start a transition lasting duration seconds. While both decks are audible, keep only the latest request instead of replacing an audible deck with a hard cut. |
| `func play_sfx(stream: AudioStream, pitch_jitter := 0.06) -> void` | Play one effect. Reuse idle voices first and steal round-robin under pressure. pitch_jitter is a fractional deviation around 1, clamped to ±50 percent. |

### Compatibility

The legacy scripts at [core/godot4](../core/godot4/) forward the registry and stage paths to the SDK. The original SmallHoursThemeBuilder still offers `static func make_nine_slice(texture_path: String, left: int, top: int, right: int, bottom: int) -> StyleBoxTexture`. The v1 launcher remains runnable. Prefer a single shared engine for new work so repeated button states reuse textures.

### Build a journal connected to a saveable inventory

A definition is either consumable effects, equipment with a slot and stats, or an empty dictionary for ordinary loot. Use nonnegative integers. Repeated additions may omit the definition to reuse it. A conflicting definition is rejected. Equipment occupies its declared slot and remains part of the owned stack.

```gdscript
extends Node
var bag := SmallHoursInventoryModel.new()
var conversation := SmallHoursDialogueQuest.new(bag)

func _ready() -> void:
    bag.gold_changed.connect(func(total: int) -> void: print("Balance ", total))
    bag.add_item("hp_vial", 2, {"hp": 30})
    bag.add_item("iron_cap", 1, {"slot": "helm", "guard": 3})
    bag.equip("iron_cap")
    print(bag.stats().guard)
    conversation.dialogue_line_shown.connect(show_line)
    if conversation.load_graph("res://examples/godot4/01_cozy_rpg_hud_and_inventory/inn.json"):
        conversation.start()
        conversation.choose(0)
        conversation.choose(0)
    var result := bag.save_to_file("user://rowan.json")
    if result != OK:
        print(error_string(result))

func show_line(id: String, text: String, labels: PackedStringArray) -> void:
    print(id, " ", text, " ", labels)
```

The [inn graph](../examples/godot4/01_cozy_rpg_hud_and_inventory/inn.json) demonstrates this format. Every destination must exist before loading. A terminal node may omit choices. A single choice may accept or complete one quest. Define the reward up front, using an empty object for a quest with no payout.

| Field | Meaning |
| --- | --- |
| start | Key in nodes for the entry line |
| nodes[id].text | Spoken string |
| nodes[id].choices | Ordered array of objects with label and next |
| requires | Optional flag name. The associated flag must be true. |
| set | Optional flag to write before the next line |
| accept | Optional quest ID. Visible only before that quest has started. |
| complete | Optional quest ID. Visible while that quest is active. |
| quests[id].gold | Optional nonnegative reward |
| quests[id].items | Optional object mapping stack IDs to positive amounts |

Delivery order is choice_selected, any quest transition, then dialogue_line_shown. On completion the inventory receives its rewards before quest_completed. A signal handler should schedule a follow-up choice on a later input or deferred call. Nested choose calls during the current transition return false.

The inventory save contains schema, counts, equipment, definitions, hp, mp, xp and gold. It deliberately excludes dialogue position, journal state and game-specific levels. Persist those separately in the game’s save coordinator. To restore a journal, load its definition first, restore validated flags and quests, then start at the entry line. If you restore only a wallet and reload a fresh story, repeatable rewards are possible across play sessions. Use one writer per save path and retain a backup when migrating schemas.

### [Small Hours add-on](../addons/small_hours_sdk/) · Optional nodes

The add-on works on its own. Enabling the plugin registers two editor node types.
Scripts can also be attached to a Node and a Label directly.

| Node | Declaration | Behavior |
| --- | --- | --- |
| SmallHoursLODAndMood | `func configure_ranges() -> bool` | Configure detail, optional proxy and optional far mesh with ordered distance boundaries. Invalid distances or a missing detail mesh return false. |
| SmallHoursLODAndMood | `func toggle_mood() -> void` | Swap whole-mesh finishes or named ArrayMesh surface maps on all configured levels. |
| SmallHoursItemCount | `func bind_inventory(model: RefCounted) -> bool` | Follow add, use and restore signals. Pass null to disconnect. |
| SmallHoursItemCount | `func set_count(quantity: int) -> void` | Display a count without editing game state. |
| SmallHoursItemCount | `func refresh() -> void` | Read the current stack after changing item_id or caption. |

## Unity 6

All types below use `SmallHours.StarterKit`. Copy both [Runtime](../sdk/unity6/Runtime/) and [Editor](../sdk/unity6/Editor/) with the folder boundary intact. Unity serializes data fields and Inspector references. Methods with a Void return can be wired to compatible UnityEvents. Use wrapper methods for signatures with multiple parameters.

### Import tools and manifest

| Type and method | Contract |
| --- | --- |
| SmallHours_Unity9SliceAutoSetup · `public static void Apply()` | Validate one Complete spec, import sprites and rebuild its database. |
| SmallHours_Unity9SliceAutoSetup · `public static void ApplyFree()` | Read the 46-row TXT beside ui_kit and create the same database format. |
| SmallHours_IconBatchImporter · `public static void Build()` | Recursively scan the selected Assets subfolder, configure eligible PNGs and rebuild the catalog. |
| SmallHours_PackManifest · `public static SmallHours_PackManifest Parse(string json)` | Validate the shared fields or throw InvalidDataException. The manifest retains optional `preview_url` and `store_url` strings. Model exposes name, glb, triangles and scale. |

```csharp
using UnityEngine;
using SmallHours.StarterKit;

public sealed class InspectPack : MonoBehaviour
{
    public TextAsset manifest;
    void Start()
    {
        var pack = SmallHours_PackManifest.Parse(manifest.text);
        Debug.Log($"{pack.title} ({pack.kind})");
        if (pack.models == null) return;
        foreach (var model in pack.models) Debug.Log(model.glb);
    }
}
```

### SmallHours_IconCatalog · ScriptableObject

Store a list of Entry objects containing id, category and sprite. Assign the optional fallback Sprite in the Inspector.

| Method | Result |
| --- | --- |
| `public void Rebuild()` | Recreate the runtime index after changing entries. |
| `public Sprite GetIcon(string id)` | Case-insensitive lookup. Missing IDs return fallback, which may be null. |
| `public IEnumerable<Entry> Filter(string category = "")` | Lazy enumeration of effective entries, optionally filtered by folder. |

### SmallHours_ThemeDatabase and SmallHours_ThemeApplier

The database’s Entry holds theme, key and sprite. The applier has database, bindings and initialTheme. A Binding pairs a target Image and key. A SpriteSwap Button attached to the same GameObject receives matching hover, pressed and disabled sprites.

| Owner | Method | Result |
| --- | --- | --- |
| Database | `public static string Normalize(string id)` | Lowercase key without spaces or underscores. |
| Database | `public Dictionary<string, Sprite> Resolve(string theme)` | Fresh case-insensitive map of usable parts. |
| Applier | `public void ApplyTheme(string theme)` | Switch matching Images. Missing bindings keep their previous artwork. |

### SmallHours_InventorySystem · MonoBehaviour

Public Item fields are id, slot, hp, mp, xp, attack, guard and magic. Slot values are None, Helm, Weapon, Shield, Armor, Ring and Boots. The read-only HP, MP, XP and Gold properties expose current totals. Event arguments carry committed changes.

| Method | Result |
| --- | --- |
| `public int Count(string id)` | Return zero for a missing stack. |
| `public bool Add(Item item, int amount = 1)` | Add a positive amount and copy the initial definition. |
| `public bool Use(string id)` | Spend one unit only when an effect applies. |
| `public bool Equip(string id)` | Assign its declared slot and return true on success. |
| `public bool Unequip(Slot slot)` | Remove a reference. An empty slot returns false. |
| `public (long attack, long guard, long magic) Stats()` | Sum the currently worn bonuses. |
| `public bool ChangeGold(int delta)` | Reject negative balances and overflow. |
| `public void Save(string path)` | Write a sibling temporary file and move or replace. Handle IO exceptions. |
| `public bool Load(string path)` | Validate then replace. Missing or rejected snapshots return false. File access errors propagate. |

| UnityEvent field | Payload |
| --- | --- |
| itemAdded | string ID, int added amount |
| itemUsed | string consumed ID |
| equipmentChanged | Slot and string ID, empty on removal |
| goldChanged | int balance |
| restored | No arguments. Refresh all views. |

### Stage, audio and example component

| Type | Signature | Usage |
| --- | --- | --- |
| SmallHours_AnimStageController | `public void PlayStateByIndex(int index)` | Zero-based position in stateNames, checked against the selected layer. |
| SmallHours_AnimStageController | `public void NextState()` | Wrap and skip missing states. |
| SmallHours_AnimStageController | `public bool PlaySemantic(string action)` | Search idle, move, attack, hit, victory, death, open, close, arm or fire aliases. |
| SmallHours_AnimStageController | `public void TriggerParameter(string triggerName)` | Set only a matching Trigger parameter. |
| SmallHours_AudioDirector | `public void CrossfadeTo(AudioClip clip, float seconds = 1.2f)` | Two looping sources with a latest-request queue. |
| SmallHours_AudioDirector | `public void PlaySfx(AudioClip clip, float pitchJitter = 0.06f)` | Bounded pool, new pitch on each play. |
| SmallHours_QuickstartExample | `public void Drink()` | Consume hp_vial. Empty and capped cases preserve counts. |
| SmallHours_QuickstartExample | `public void Attack()` | Request the attack alias from the optional stage. |
| SmallHours_QuickstartExample | `public void SaveGame()` | Write small-hours-example.json in persistentDataPath. |

See the [Unity example source](../examples/unity6/SmallHours_QuickstartExample.cs) for serialized bindings and event subscription lifetimes.

[Contents](00-HANDBOOK-INDEX.md) · [Next chapter](07-TROUBLESHOOTING-AND-FAQ.md)


### [ZeroGCShopLoop](../examples/unity6/ZeroGCShopLoop/) · Shop simulation

| Class | Declaration | Behavior |
| --- | --- | --- |
| DisplayShelfStocking | `public int Nearest(Vector3 hit)` | Project a world hit into local XY, skip missing anchors, return the first closest slot or −1. |
| PooledOrderQueue | `public bool TryEnqueue(Ticket ticket)` | Refuse overflow without dropping the oldest order. |
| PooledOrderQueue | `public bool TryPeek(out Ticket ticket)` | Read the next order without changing the ring. |
| PooledOrderQueue | `public bool TryDequeue(out Ticket ticket)` | Remove the oldest order or return false if empty. |
| ZeroGCAllocationProbe | `public void RunProbe()` | Warm up, test the thread counter and run 1,302 steps. |
