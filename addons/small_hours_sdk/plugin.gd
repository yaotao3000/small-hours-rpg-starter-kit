@tool
extends EditorPlugin
## Editor registration only. Scenes keep their scripts when the plugin is disabled.

const SWITCHER := preload("godot4_lod_and_mood_switcher.gd")
const COUNTER := preload("rpg_adapter.gd")

## Expose both runtime scripts in the Create New Node dialog.
func _enter_tree() -> void:
	var icons := EditorInterface.get_base_control()
	add_custom_type("SmallHoursLODAndMood", "Node", SWITCHER, icons.get_theme_icon("MeshInstance3D", "EditorIcons"))
	add_custom_type("SmallHoursItemCount", "Label", COUNTER, icons.get_theme_icon("Label", "EditorIcons"))

## Remove only the two types registered by this plugin.
func _exit_tree() -> void:
	remove_custom_type("SmallHoursItemCount")
	remove_custom_type("SmallHoursLODAndMood")
