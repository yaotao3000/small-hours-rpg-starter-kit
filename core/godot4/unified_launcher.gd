extends Control
## Unified launcher combining Small Hours 2D RPG UI + 3D Drop-In Asset Stage
## inside ONE reusable Godot 4.7+ codebase.

const HEARTH_SCENE := preload("res://hearth.tscn")

@export var showcase: PackedScene
var _showcase: Control
var _ui_container: Control
var _stage_container: SubViewportContainer
var _stage: SmallHoursStage3D
var _sidebar: VBoxContainer
var _clip_box: VBoxContainer
var _status_label: Label
var _models: Array[Dictionary] = []

## Scan the legacy pack list before creating its model buttons.
func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	_models = SmallHoursPackRegistry.discover_models()
	_build_layout()
	_show_mode(0)

## Mount both original scenes. Shared 3D setup now lives in the SDK stage.
func _build_layout() -> void:
	_ui_container = Control.new()
	_ui_container.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_ui_container)
	var hearth := HEARTH_SCENE.instantiate()
	_ui_container.add_child(hearth)

	_stage_container = SubViewportContainer.new()
	_stage_container.set_anchors_preset(PRESET_FULL_RECT)
	_stage_container.stretch = true
	add_child(_stage_container)

	var vp := SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_stage_container.add_child(vp)

	_stage = SmallHoursStage3D.new()
	vp.add_child(_stage)

	var panel := PanelContainer.new()
	panel.position = Vector2(24.0, 82.0)
	panel.custom_minimum_size = Vector2(360.0, 0.0)
	panel.add_theme_stylebox_override("panel", SmallHoursThemeBuilder.make_nine_slice("res://ui_kit/tooltip.png", 44, 44, 44, 44))
	_stage_container.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	_sidebar = VBoxContainer.new()
	_sidebar.add_theme_constant_override("separation", 8)
	margin.add_child(_sidebar)

	var heading := Label.new()
	heading.text = "Drop-In 3D Packs (%d loaded)" % _models.size()
	_sidebar.add_child(heading)

	for i in range(_models.size()):
		var m := _models[i]
		var btn := Button.new()
		btn.text = "%s (%d tris)" % [String(m.get("name", "Model")), int(m.get("triangles", 0))]
		btn.pressed.connect(func() -> void: _select_model(i))
		_sidebar.add_child(btn)

	_status_label = Label.new()
	_status_label.text = "Drag to orbit · Scroll to zoom"
	_sidebar.add_child(_status_label)

	_clip_box = VBoxContainer.new()
	_clip_box.add_theme_constant_override("separation", 6)
	_sidebar.add_child(_clip_box)

	var topbar := HBoxContainer.new()
	topbar.position = Vector2(680.0, 16.0)
	topbar.add_theme_constant_override("separation", 12)
	add_child(topbar)

	var btn_ui := Button.new()
	btn_ui.text = "1 · Cozy RPG UI Demo (2D)"
	btn_ui.pressed.connect(func() -> void: _show_mode(0))
	topbar.add_child(btn_ui)

	var btn_3d := Button.new()
	btn_3d.text = "2 · Unified 3D Asset Stage (%d Models)" % _models.size()
	btn_3d.pressed.connect(func() -> void: _show_mode(1))
	topbar.add_child(btn_3d)

	var harbor := Button.new()
	harbor.text = "07 · Fjordhold 3D"
	harbor.pressed.connect(_show_mode.bind(2))
	topbar.add_child(harbor)

## Mount the harbor only while visible so hidden cameras cannot handle shortcuts.
func _show_mode(mode: int) -> void:
	_ui_container.visible = (mode == 0)
	_stage_container.visible = (mode == 1)
	if is_instance_valid(_showcase):
		_showcase.free()
	if mode == 2:
		_showcase = showcase.instantiate()
		add_child(_showcase)
		move_child(_showcase, -2)
	if mode == 1 and _models.size() > 0 and _stage != null:
		_select_model(0)

## Load model idx and repopulate its clip buttons from the actual imported scene.
func _select_model(idx: int) -> void:
	var m := _models[idx]
	var clips := _stage.load_model(String(m.get("glb", "")), float(m.get("scale", 1.0)))
	for child in _clip_box.get_children():
		child.queue_free()
	_status_label.text = "%s · %d animations" % [String(m.get("name", "")), clips.size()]
	for clip_name in clips:
		var cb := Button.new()
		cb.text = "▶ %s" % clip_name
		cb.pressed.connect(func() -> void: _stage.play_clip(clip_name))
		_clip_box.add_child(cb)
