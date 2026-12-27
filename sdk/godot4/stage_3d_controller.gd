# Small Hours Universal Game Asset SDK v2.1.0 (MIT) · Catalog & Docs: https://small-hours-assets.vercel.app/
class_name SmallHoursStage3D
extends Node3D
## Isolated showroom. Add to a SubViewport with its own World3D before load_model.
## Camera and pedestal follow the imported dimensions, preserving authored scale.

const ALIASES := {
	"idle":["idle","stand","rest"],"move":["walk","run","hop","move","fly","crawl"],
	"attack":["attack","slash","strike","slam","bite","cast","shoot"],
	"hit":["hit","hurt","react","damage"],"death":["death","die","fall"],
	"victory":["victory","taunt","celebrate","cheer"],
	"open":["open","activate","pull"],"close":["close","reset","idle"],
	"arm":["armed","idle"],"fire":["trigger","strike","fire"]}
var _pivot := Node3D.new()
var _camera := Camera3D.new()
var _platform := Node3D.new()
var _model: Node3D
var _players := {}
var _lights: Array[DirectionalLight3D] = []
var _originals := {}
var _radius := 1.0
var _distance := 1.0
var _zoom := 1.0
var _dragging := false
var _environment := Environment.new()

## Three independent lights keep the silhouette readable against a dark background.
func _ready() -> void:
	var world := WorldEnvironment.new()
	_environment.background_mode = Environment.BG_COLOR
	_environment.background_color = Color("13252a")
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = Color("c5d4ed")
	_environment.ambient_light_energy = 0.46
	_environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	world.environment = _environment
	add_child(world)
	for angle in [Vector3(-42,32,0),Vector3(-20,-55,0),Vector3(-25,-144,0)]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = angle
		light.shadow_enabled = _lights.is_empty()
		_lights.append(light)
		add_child(light)
	set_lighting("studio")
	add_child(_platform)
	# Three machined rings give scale cues even for models with no shadow texture.
	_disc(1.03,-0.095,0.11,Color("142129"),0.4)
	_disc(1.015,-0.036,0.012,Color("dba35f"),0.6)
	_disc(1.0,-0.015,0.03,Color("29404a"),0.2)
	_disc(0.93,0.001,0.002,Color("cfa26a"),0.5)
	_disc(0.92,0.003,0.002,Color("263a42"),0.15)
	add_child(_pivot)
	_pivot.add_child(_camera)
	_camera.fov = 35
	_camera.current = true
	get_viewport().size_changed.connect(_fit)
	reset_camera()

## Construct a unit turntable part. The platform parent scales all parts together.
func _disc(radius: float, y: float, height: float, tint: Color, metal: float) -> void:
	var part := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 128
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	part.mesh = mesh
	var surface := StandardMaterial3D.new()
	surface.albedo_color = tint
	surface.metallic = metal
	surface.roughness = 0.58
	part.material_override = surface
	part.position.y = y
	_platform.add_child(part)

## Set studio, ember or moon light temperatures without replacing the scene.
func set_lighting(preset: String) -> void:
	var palette: Array = {
		"ember":["ffbc7b","f8925c","fff2ac"],"moon":["9cceff","9b91ff","54ffed"]
	}.get(preset,["fff0db","bbdcff","ffdc94"])
	for i in _lights.size():
		_lights[i].light_color = Color(palette[i])
		_lights[i].light_energy = [1.6,0.72,1.3][i]

## Instantiate a GLB, center the union of mesh bounds, and return exact clip names.
## A missing scene leaves the previous exhibit intact. A static model has no clips.
func load_model(glb_path: String, model_scale: float = 1.0) -> PackedStringArray:
	var names := PackedStringArray()
	# Load and instantiate before replacing anything. A failed selection should
	# leave the last usable model and its debug material untouched.
	if not is_inside_tree() or model_scale <= 0 or not ResourceLoader.exists(glb_path):
		return names
	var packed := load(glb_path) as PackedScene
	if not packed:
		return names
	var next := packed.instantiate() as Node3D
	if not next:
		return names
	set_wireframe(false)
	if _model:
		_model.free()
	_model = next
	add_child(_model)
	_model.scale *= model_scale
	var bounds := AABB()
	var first := true
	for node in _model.find_children("*","MeshInstance3D",true,false):
		var mesh := node as MeshInstance3D
		# Imported children often have their own rotations and unit conversions.
		var local := global_transform.affine_inverse() * mesh.global_transform
		var box := local * mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	_model.position -= Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
	_radius = maxf(bounds.size.length()*0.5,0.01)
	_pivot.position.y = bounds.size.y * 0.5
	var base := maxf(maxf(bounds.size.x,bounds.size.z)*0.8,_radius*0.88)
	_platform.scale = Vector3.ONE * base
	_players.clear()
	for node in _model.find_children("*","AnimationPlayer",true,false):
		var player := node as AnimationPlayer
		# One persistent listener per player avoids duplicated callbacks on rapid switches.
		player.animation_finished.connect(_repeat_clip.bind(player))
		for clip in player.get_animation_list():
			if clip != "RESET" and not _players.has(clip):
				_players[clip] = player
				names.append(clip)
	reset_camera()
	play_semantic("idle")
	return names

## Play an exact animation key. Loop locomotion only, without editing shared resources.
## Manual replay also works for a one-shot that has just reached its last frame.
func play_clip(clip_name: String, repeat := false) -> bool:
	if not _players.has(clip_name):
		return false
	var player: AnimationPlayer = _players[clip_name]
	player.set_meta("loop_clip",clip_name if repeat else "")
	player.stop(true)
	player.play(clip_name,0.1)
	return true

## An interrupted loop must never override a later attack or death.
func _repeat_clip(finished: StringName, player: AnimationPlayer) -> void:
	if finished == player.get_meta("loop_clip",""):
		player.play(finished)

## Match semantic aliases against imported clip names. False means the rig lacks that action.
func play_semantic(action: String) -> bool:
	for token in ALIASES.get(action.to_lower(),[action.to_lower()]):
		for clip in _players:
			if token in clip.to_lower():
				return play_clip(clip,action.to_lower() in ["idle","move","arm"])
	return false

## Use an instance-only material for mesh inspection. Restore any author overrides exactly.
func set_wireframe(enabled: bool) -> void:
	if not _model:
		return
	if not enabled:
		for mesh in _originals:
			mesh.material_override = _originals[mesh]
		_originals.clear()
		return
	if not _originals.is_empty():
		return
	var wire := ShaderMaterial.new()
	wire.shader = Shader.new()
	wire.shader.code = "shader_type spatial; render_mode unshaded, wireframe; void fragment(){ALBEDO=vec3(0.5,0.95,0.82);}"
	for node in _model.find_children("*","MeshInstance3D",true,false):
		_originals[node] = node.material_override
		node.material_override = wire

## Restore a three-quarter view with a shallow downward tilt.
func reset_camera() -> void:
	_pivot.rotation = Vector3(-0.20,0.32,0)
	_zoom = 1.0
	_fit()

## Fit the bounding sphere against the narrower field of view, even in a portrait panel.
func _fit() -> void:
	var extent := get_viewport().get_visible_rect().size
	# Vertical FOV stays fixed. The horizontal half-angle shrinks on narrow
	# viewports, so choose the smaller angle to keep the whole sphere in frame.
	var angle := atan(tan(deg_to_rad(_camera.fov*0.5))*minf(1,extent.x/maxf(extent.y,1)))
	_distance = _radius / maxf(0.01,sin(angle))
	_camera.near = _radius * 0.01
	_camera.far = _distance * 10
	_camera.position.z = _distance * _zoom

## Handle input only in this viewport so hovering a UI slider never moves the exhibit.
func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_dragging = event.pressed
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			_zoom = clampf(_zoom * (0.9 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1),0.35,2.5)
			_fit()
	elif event is InputEventMouseMotion and _dragging:
		_dragging = event.button_mask & MOUSE_BUTTON_MASK_LEFT != 0
		if _dragging:
			_pivot.rotation.y -= event.relative.x*0.008
			_pivot.rotation.x = clampf(_pivot.rotation.x-event.relative.y*0.006,-1.4,0.24)
