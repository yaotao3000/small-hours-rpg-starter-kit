extends "res://examples/godot4/workbench.gd"
## One Godot unit is one metre. All input here also works when running this scene with F6.
const SmallHoursLODAndMood := preload("res://addons/small_hours_sdk/godot4_lod_and_mood_switcher.gd")
const HERE := "res://examples/godot4/07_3d_dual_season_modular_showcase/"
const FAMILIES := {
	"Timber": ["Pine", "Oak", "Tar", "Bone"], "Metal": ["Iron", "Brass"],
	"Weave": ["Crimson", "Teal", "Flax"], "Fibre": ["Hemp"], "Stone": ["Clay"],
	"Glow": ["Fire", "Coals"]
}
const PITCH := 4.0
const MAX_BAYS := 3
const TARGET := Vector3(0.05, 2.65, 1.2)
const DISTANCES := [16.0, 25.0, 39.0]
const MID := 21.0
const FAR := 32.0

var modules: Array[SmallHoursLODAndMood] = []
var bays: Array[Node3D] = []
var triangles := [0, 0, 0]
var winter := false
var swaps := 0
var lod := 0
var inspecting := false
var camera := Camera3D.new()
var _world := Node3D.new()
var _autumn: Dictionary[String, Material]
var _winter: Dictionary[String, Material]
var _sun := DirectionalLight3D.new()
var _sky := ShaderMaterial.new()
var _sea := ShaderMaterial.new()
var _env := Environment.new()
var _angle := 0.31
var _original_msaa: Viewport.MSAA
var _distance_index := 0
var _mood: Label
var _count: Label
var _stats: Label
var _view: Label
var _extend: Button

## Load the two material libraries once. New bays share existing textures and meshes.
func _ready() -> void:
	_original_msaa = get_viewport().msaa_3d
	get_viewport().msaa_3d = Viewport.MSAA_4X
	_autumn = _materials("Autumn")
	_winter = _materials("Winter")
	add_child(_world)
	_world.add_child(camera)
	_lighting()
	_hud()
	_module(_world, "DrakkarLongship", Vector3(0,-0.38,0))
	extend()
	_set_sky()

## Restore the host project quality setting when switching to another example.
func _exit_tree() -> void:
	get_viewport().msaa_3d = _original_msaa

## ORM uses linear occlusion, roughness and metalness in R, G and B respectively.
func _materials(season: String) -> Dictionary[String, Material]:
	var library: Dictionary[String, Material] = {}
	var prefix := HERE + "textures/" + season + "_"
	for family: String in FAMILIES:
		for slot: String in FAMILIES[family]:
			var mat := ORMMaterial3D.new()
			mat.resource_name = season + " " + slot
			mat.albedo_texture = load(prefix + slot + "_BaseColor.webp")
			mat.orm_texture = load(prefix + family + "_ORM.webp")
			mat.normal_enabled = true
			mat.normal_texture = load(prefix + family + "_NormalGL.webp")
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			if family == "Glow":
				mat.emission_enabled = true
				mat.emission_texture = load(prefix + slot + "_Emissive.webp")
				mat.emission_energy_multiplier = 1.8
			library[slot] = mat
	return library

## Three real authored meshes, one switcher. Give every level the same world-space
## bounding box so the renderer and the HUD measure distance from exactly TARGET.
func _module(parent: Node3D, asset: String, at: Vector3, rotation_x := 0.0) -> void:
	var pivot := Node3D.new()
	pivot.name = asset
	pivot.position = at
	pivot.rotation.x = rotation_x
	parent.add_child(pivot)
	var levels: Array[MeshInstance3D] = []
	for index in 3:
		var part := MeshInstance3D.new()
		var mesh: ArrayMesh = load(HERE + "meshes/%s_LOD%d.res" % [asset, index])
		part.mesh = mesh
		pivot.add_child(part)
		part.custom_aabb = AABB(pivot.to_local(TARGET) - Vector3.ONE * 12, Vector3.ONE * 24)
		levels.append(part)
		# Indexed and non-indexed triangle lists have different element counts.
		for surface_index in part.mesh.get_surface_count():
			var count := mesh.surface_get_array_index_len(surface_index)
			if count <= 0:
				count = mesh.surface_get_array_len(surface_index)
			triangles[index] += int(count / 3.0)
	var switcher := SmallHoursLODAndMood.new()
	switcher.detail = levels[0]
	switcher.proxy_mesh = levels[1]
	switcher.far_mesh = levels[2]
	switcher.switch_at = MID
	switcher.far_at = FAR
	switcher.cull_at = 0
	switcher.primary_surfaces = _autumn
	switcher.alternate_surfaces = _winter
	switcher.use_alternate = winter
	pivot.add_child(switcher)
	modules.append(switcher)

## Lay a 4 m stave panel flat to form a pier. Decorative caps overhang its pitch.
## Derive X from the integer slot, never from the mesh bounds or the previous transform.
func extend() -> void:
	if bays.size() >= MAX_BAYS:
		return
	var bay := Node3D.new()
	bay.position = Vector3((bays.size() - 1) * PITCH, 0.14, 3.32)
	_world.add_child(bay)
	bays.append(bay)
	_module(bay, "StaveWallBay", Vector3.ZERO, PI/2)
	_module(bay, "IronBrazier", Vector3(-1.42,0.20,0.72))
	_module(bay, "MeadBarrel", Vector3(1.05,0.20,1.54))
	_module(bay, "VikingShieldRound", Vector3(1.05,0.20,2.18), -0.18)
	var flame := OmniLight3D.new()
	flame.position = Vector3(-1.42,1.92,0.72)
	flame.light_color = Color("ff9845")
	flame.light_energy = 2.6
	flame.omni_range = 3.4
	bay.add_child(flame)
	_extend.disabled = bays.size() == MAX_BAYS
	if _extend.disabled:
		_extend.text = "Pier complete"
	if not inspecting:
		_orbit()
	_refresh()

## Apply the same transition to every mesh. Season changes never rebuild geometry.
func swap() -> void:
	winter = not winter
	swaps += 1
	for component in modules:
		component.toggle_mood()
	_set_sky()
	_refresh()

## The L key moves the camera, leaving visibility decisions to Godot's distance ranges.
func step_distance() -> void:
	inspecting = false
	_distance_index = (_distance_index + 1) % DISTANCES.size()
	_orbit()
	_refresh()

## Inspect from the pier at eye height. No mouse capture or project Input Map needed.
func change_view() -> void:
	inspecting = not inspecting
	if inspecting:
		camera.fov = 73.0
		camera.position = bays[0].position + Vector3(0,2.06,3.0)
		camera.look_at(Vector3(0,2.96,0))
	else:
		_orbit()
	_refresh()

## Keep the model legible while comparing the three distances with a longer lens.
func _orbit() -> void:
	var radius: float = DISTANCES[_distance_index]
	camera.fov = rad_to_deg(2.0*atan((5.95 + 0.27*(bays.size()-1))/radius))
	camera.position = TARGET + Vector3(sin(_angle),0.18,cos(_angle)).normalized()*radius
	# A longer dock needs a little more room above the key legend.
	camera.look_at(TARGET - Vector3.UP * 0.18 * (bays.size() - 1))

## Track the actual camera distance even when walking. Only update text on changes.
func _process(delta: float) -> void:
	if inspecting:
		var move := Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),0,
			float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
		var turn := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
		camera.rotation.y -= turn.x*delta*1.6
		camera.rotation.x = clampf(camera.rotation.x-turn.y*delta*1.2,-1.1,1.1)
		camera.position += move.normalized().rotated(Vector3.UP,camera.rotation.y)*delta*3.0
		camera.position.x = clampf(camera.position.x,-5.88,bays.back().position.x+1.88)
		camera.position.z = clampf(camera.position.z,3.48,6.76)
	else:
		_angle += delta * 0.065
		_orbit()
	if lod != _active_level():
		_refresh()

## Keyboard shortcuts and the four clickable buttons call identical actions.
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not event.is_command_or_control_pressed():
		match event.keycode:
			KEY_M: swap()
			KEY_G: extend()
			KEY_L: step_distance()
			KEY_C: change_view()
			_: return
		get_viewport().set_input_as_handled()

## Isolate the backdrop from gameplay. The plane and the sky are presentation only.
func _lighting() -> void:
	_sky.shader = preload("fjord.gdshader")
	_env.background_mode = Environment.BG_SKY
	_env.sky = Sky.new()
	_env.sky.sky_material = _sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_energy = 0.58
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.glow_enabled = true
	_env.glow_intensity = 0.55
	_env.ssao_enabled = true
	_env.ssr_enabled = true
	_env.ssr_max_steps = 64
	camera.environment = _env
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 68
	_world.add_child(_sun)
	_sun.look_at(Vector3(-0.67,-0.82,-0.49))
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1200,1200)
	water.mesh = plane
	_sea.shader = preload("tide.gdshader")
	_sea.set_shader_parameter("ripples", preload("textures/Autumn_Water_NormalGL.webp"))
	water.material_override = _sea
	_world.add_child(water)

## The lighting follows the PBR swap, including the colors reflected in the water.
func _set_sky() -> void:
	_sky.set_shader_parameter("winter", winter)
	_env.ambient_light_color = Color("a3c8ff" if winter else "ffe7cc")
	_sun.light_color = Color("c9e4ff" if winter else "ffda9b")
	_sun.light_energy = 1.55 if winter else 1.95
	_sea.set_shader_parameter("deep",Color("143351" if winter else "0a3439"))
	_sea.set_shader_parameter("shallow",Color("32759b" if winter else "12686a"))

## Reserve the top 108 pixels for Example 06. Use the same fonts as the other exhibits.
func _hud() -> void:
	card(self,48,154,415,190,"0b2025ed","90754d")
	caption(self,"07    /    NORDIC HARBOR",76,170,370,GOLD,19)
	words(self,"Fjordhold",74,197,380,79,66,CREAM,TITLE)
	_mood = caption(self,"",77,286,227,JADE,24)
	_count = caption(self,"",309,287,145,CREAM,21)
	card(self,1344,154,528,110,"0b2025ed","58767a")
	_stats = caption(self,"",1372,172,487,CREAM,25)
	_view = caption(self,"",1372,213,488,MUTED,19)
	card(self,372,949,1176,98,"0b1e24f5","90754d")
	chip(self,"[M]   Swap finish",396,971,258,swap,true)
	_extend = chip(self,"[G]   Snap 4 m bay",669,971,285,extend)
	chip(self,"[L]   Distance LOD",969,971,268,step_distance)
	chip(self,"[C]   Orbit / Walk",1252,971,271,change_view)

## Match the hard visibility boundaries set on the add-on.
func _active_level() -> int:
	var metres := camera.position.distance_to(TARGET)
	return 2 if metres >= FAR else (1 if metres >= MID else 0)

## Triangle estimates cover the imported models only, excluding the sea and HUD.
func _refresh() -> void:
	var metres := camera.position.distance_to(TARGET)
	lod = _active_level()
	_mood.text = "Winter frost" if winter else "Autumn timber"
	_mood.add_theme_color_override("font_color",Color("91d9ff" if winter else GOLD))
	_count.text = "%d swap%s" % [swaps, "" if swaps == 1 else "s"]
	_stats.text = "LOD%d     /     ~%d tris     /     %d of %d bays" % [lod,triangles[lod],bays.size(),MAX_BAYS]
	_view.text = "WALK    ·    WASD to move    ·    Arrows to look" if inspecting else "ORBIT    ·    %.0f m camera    ·    4 m grid" % metres
