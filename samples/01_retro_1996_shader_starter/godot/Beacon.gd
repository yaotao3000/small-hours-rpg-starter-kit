extends Node3D

const Art = preload("res://Art.gd")
var island := Node3D.new()
var paints := {}
var snap := true
var dither := true
var status: Label

func _ready() -> void:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 8.35
	add_child(camera)
	camera.position = Vector3(0, 3.8, 12)
	camera.look_at(Vector3.ZERO)
	var sky := MeshInstance3D.new()
	var backdrop := QuadMesh.new()
	var height := camera.size
	backdrop.size = Vector2(height * 16.0/9.0,height)
	sky.mesh = backdrop
	var sky_paint := StandardMaterial3D.new()
	sky_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sky_paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sky_paint.albedo_texture = Art.texture("Sundown")
	sky.material_override = sky_paint
	camera.add_child(sky)
	sky.position.z = -16
	add_child(island)
	build_beacon()
	var ui := CanvasLayer.new()
	add_child(ui)
	status = Art.badge(ui, 433, 646, 414)
	refresh()

# Low-poly frustums share one shader material per paint color.
func part(x: float, y: float, z: float, top: float, base: float, height: float, tint: String, sides := 8) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.rings = 0
	mesh.top_radius = top
	mesh.bottom_radius = base
	mesh.height = height
	if not paints.has(tint):
		var material := ShaderMaterial.new()
		material.shader = preload("res://Retro.gdshader")
		material.set_shader_parameter("paint", Color(tint))
		paints[tint] = material
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = paints[tint]
	item.position = Vector3(x, y, z)
	island.add_child(item)

func build_beacon() -> void:
	part(0,-2.65,0,3.05,2.68,0.52,"40345e",12)
	part(0,-2.24,0,2.81,3.07,0.42,"e38668",12)
	part(0,-1.96,0,2.76,2.83,0.18,"86bb73",12)
	for i in range(5):
		part(0,-1.54+i*0.65,0,0.9-i*0.08,0.98-i*0.08,0.66,
			"ffdfac" if i%2==0 else "ed494a")
	part(0,1.43,0,0.98,0.74,0.22,"392d53")
	part(0,1.96,0,0.55,0.55,0.9,"ffca47")
	for i in range(8):
		var a := i*PI/4
		part(sin(a)*0.54,1.96,cos(a)*0.54,0.047,0.047,0.92,"4e3154")
		part(sin(a)*0.9,1.72,cos(a)*0.9,0.028,0.028,0.45,"392d53")
	part(0,2.67,0,0.05,0.86,0.62,"db3746")
	part(0,3.08,0,0.03,0.08,0.4,"432f50")
	part(0,-1.35,0.87,0.25,0.29,1.06,"4e3154")
	for i in range(4):
		part(0,-1.84,1.34+i*0.36,0.22,0.25,0.08,"f9bb82",6)
	for tree in [Vector3(-1.72,1.2,0.33), Vector3(1.65,0.85,0.85), Vector3(1.75,1.1,-0.68), Vector3(-0.72,0.85,-1.6)]:
		part(tree.x,-1.6,tree.z,0.12,0.12,0.65,"663952")
		for j in range(3):
			part(tree.x,-1.57+(0.48+j*0.46)*tree.y,tree.z,0,(0.72-j*0.11)*tree.y,1.32*tree.y,
				["195063","267872","54ab78"][j],7)

func refresh() -> void:
	for material in paints.values():
		material.set_shader_parameter("snap", snap)
		material.set_shader_parameter("dither", dither)
	status.text = "[V]  Snap  %s       [D]  Dither  %s" % ["ON" if snap else "OFF", "ON" if dither else "OFF"]

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		if event.keycode == KEY_V:
			snap = not snap
		if event.keycode == KEY_D:
			dither = not dither
		refresh()

func _process(delta: float) -> void:
	island.rotate_y(0.32 * delta)
