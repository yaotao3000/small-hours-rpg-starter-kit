extends "res://examples/godot4/workbench.gd"
## A scrollable model picker and clip deck use the same discovered metadata as the hub.
var stage: SmallHoursStage3D
var models: Array[Dictionary] = []
var clips := PackedStringArray()
var _summary: Label
var _model_name: Label
var _status: Label
var _list := GridContainer.new()
var _wire: Button
var _lights: Button
var _index := 0

## Exclude the three dedicated vault props. Every additional pack remains browsable.
func _ready() -> void:
	heading("Character stage","Drag to orbit    /    Scroll to zoom    /    Select a clip to play it on the rig")
	stage = showroom(72,264,1110,750)
	var p := card(self,1210,261,640,756)
	_model_name = words(p,"",36,22,565,71,45,CREAM,TITLE)
	_model_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_summary = caption(p,"",38,102,570,GOLD,22)
	rule(p,38,158,564,EDGE)
	caption(p,"ANIMATION CLIPS",38,183,490,JADE,19)
	var scroll := ScrollContainer.new()
	place(p,scroll,38,237,582,224)
	scroll.mouse_filter = MOUSE_FILTER_STOP
	scroll.add_child(_list)
	_list.columns = 2
	_list.add_theme_constant_override("h_separation",14)
	_list.add_theme_constant_override("v_separation",14)
	_status = caption(p,"",38,462,563)
	_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	rule(p,38,521,564,EDGE)
	caption(p,"VIEWPORT",38,545,450,JADE,19)
	_lights = chip(p,"Light  ·  Studio",38,604,270,_cycle)
	_wire = chip(p,"Wireframe",322,604,280,_toggle_wire)
	chip(p,"Reset camera",38,674,564,stage.reset_camera)
	var picker := OptionButton.new()
	place(self,picker,1250,156,597,65)
	picker.mouse_filter = MOUSE_FILTER_STOP
	picker.add_theme_font_size_override("font_size",26)
	picker.add_theme_stylebox_override("normal",surface(PANEL,EDGE))
	picker.fit_to_longest_item = false
	var initial := 0
	for model in SmallHoursPackRegistry.discover_models():
		if model.pack_id in ["3d_dungeon_traps_v3_free","3d_espresso_v21_free"]:
			continue
		if model.pack_id == "3d_goblin_raider_v3_free":
			initial = models.size()
		models.append(model)
		picker.add_item("   " + model.name)
	picker.item_selected.connect(select_model)
	if models.size():
		picker.select(initial)
		select_model(initial)

## Replace the exhibit and construct controls from actual AnimationPlayer keys.
func select_model(index: int) -> void:
	clear_children(_list)
	var model := models[index]
	clips = stage.load_model(model.glb,model.get("scale",1.0))
	_model_name.text = model.name
	var tris := "%s triangles" % int(model.triangles) if model.has("triangles") else "Imported GLB"
	_summary.text = "%s    /    %d clips    /    ACES" % [tris,clips.size()]
	_wire.text = "Wireframe"
	_status.text = "Playing   ·   Idle" if stage.play_semantic("idle") else "Rest pose"
	for clip in clips:
		var btn := chip(_list,clip.capitalize(),0,0,272,_play.bind(clip), "idle" in clip.to_lower())
		btn.custom_minimum_size = Vector2(272,57)
		btn.clip_text = true
		btn.tooltip_text = clip

## Play one clip and preserve the original key for copy/paste into gameplay scripts.
func _play(clip: String) -> void:
	stage.play_clip(clip,"idle" in clip.to_lower())
	_status.text = "Playing   ·   " + clip

## Cycle three color-temperature presets while preserving camera orientation.
func _cycle() -> void:
	_index = (_index+1)%3
	var lighting: String = ["studio","ember","moon"][_index]
	stage.set_lighting(lighting)
	_lights.text = "Light  ·  " + lighting.capitalize()

## Restore the underlying material when the debugger is dismissed.
func _toggle_wire() -> void:
	var enable := _wire.text == "Wireframe"
	stage.set_wireframe(enable)
	_wire.text = "Show materials" if enable else "Wireframe"
