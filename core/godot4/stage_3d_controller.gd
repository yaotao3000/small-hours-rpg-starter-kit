class_name SmallHoursStage3D
extends Node3D
## Unified 3D showcase stage & animation controller for ANY Small Hours GLB pack.
## Drop new free or paid GLB models into res://packs/<pack>/pack.json to load them here.

var _pivot: Node3D
var _camera: Camera3D
var _current_model: Node3D
var _anim_player: AnimationPlayer
var _yaw: float = 0.45
var _pitch: float = -0.22
var _distance: float = 3.2
var _dragging: bool = false

func _ready() -> void:
	_setup_stage()

func _setup_stage() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.09, 0.13, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.60, 0.72, 1.0)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env_node.environment = env
	add_child(env_node)

	var key := DirectionalLight3D.new()
	key.light_energy = 1.6
	key.shadow_enabled = true
	key.rotation_degrees = Vector3(-42.0, 32.0, 0.0)
	add_child(key)

	var rim := DirectionalLight3D.new()
	rim.light_energy = 0.85
	rim.light_color = Color(0.75, 0.85, 1.0, 1.0)
	rim.rotation_degrees = Vector3(-18.0, -145.0, 0.0)
	add_child(rim)

	var floor_mesh := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.85
	cyl.bottom_radius = 1.95
	cyl.height = 0.12
	floor_mesh.mesh = cyl
	floor_mesh.position = Vector3(0.0, -0.06, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.15, 0.20, 1.0)
	mat.roughness = 0.65
	mat.metallic = 0.2
	floor_mesh.material_override = mat
	add_child(floor_mesh)

	_pivot = Node3D.new()
	_pivot.position = Vector3(0.0, 0.85, 0.0)
	add_child(_pivot)

	_camera = Camera3D.new()
	_camera.fov = 38.0
	_pivot.add_child(_camera)
	_update_camera()

func load_model(glb_path: String, model_scale: float = 1.0) -> PackedStringArray:
	if _current_model != null:
		_current_model.queue_free()
		_current_model = null
	_anim_player = null
	var packed := load(glb_path) as PackedScene
	if packed == null:
		return PackedStringArray()
	var inst := packed.instantiate() as Node3D
	if inst == null:
		return PackedStringArray()
	inst.scale = Vector3.ONE * model_scale
	add_child(inst)
	_current_model = inst
	_anim_player = _find_animation_player(inst)
	var clips := PackedStringArray()
	if _anim_player != null:
		for anim_name in _anim_player.get_animation_list():
			if anim_name != "RESET":
				clips.append(String(anim_name))
		if clips.size() > 0:
			play_clip(clips[0])
	return clips

func play_clip(clip_name: String) -> void:
	if _anim_player != null and _anim_player.has_animation(clip_name):
		var anim := _anim_player.get_animation(clip_name)
		if anim != null:
			anim.loop_mode = Animation.LOOP_LINEAR
		_anim_player.play(clip_name)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_distance = clampf(_distance - 0.25, 1.4, 7.0)
			_update_camera()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_distance = clampf(_distance + 0.25, 1.4, 7.0)
			_update_camera()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_yaw -= mm.relative.x * 0.008
		_pitch = clampf(_pitch - mm.relative.y * 0.006, -1.1, 0.35)
		_update_camera()

func _update_camera() -> void:
	if _pivot == null or _camera == null:
		return
	_pivot.rotation = Vector3(_pitch, _yaw, 0.0)
	_camera.position = Vector3(0.0, 0.0, _distance)
	_camera.look_at(_pivot.global_position, Vector3.UP)
