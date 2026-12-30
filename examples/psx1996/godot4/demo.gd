# SPDX-License-Identifier: MIT
extends Node3D

# Signal Point. All shapes, lighting and the pier texture are made here.
const RETRO = preload("psx1996_retro.gdshader")
const INK = "203046"
const RED = "e13c32"
const IVORY = "fff0cd"
const WOOD = "925234"
const GOLD = "ffb333"

var snap := true
var affine := true
var dither := true
var materials := {}
var camera := Camera3D.new()
var hud := Label.new()
var clock := 0.0
var glints: Array[MeshInstance3D] = []
var flag := Node3D.new()

func _ready() -> void:
	seed(1996)
	_lighting()
	_coast()
	_tower()
	_pier()
	add_child(camera)
	add_child(hud)
	hud.position = Vector2(22, 20)
	hud.add_theme_font_size_override("font_size", 19)
	hud.add_theme_constant_override("outline_size", 7)
	hud.add_theme_color_override("font_outline_color", Color("122033"))
	refresh()
	pose(0.0)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_V: snap = not snap
		KEY_A: affine = not affine
		KEY_D: dither = not dither
		_: return
	refresh()

func refresh() -> void:
	for mat: ShaderMaterial in materials.values():
		mat.set_shader_parameter("vertex_snap", snap)
		mat.set_shader_parameter("affine_uv", affine)
		mat.set_shader_parameter("dither", dither)
	hud.text = "[V]  Snap %s     [A]  Affine %s     [D]  Dither %s" % [
		"ON" if snap else "OFF", "ON" if affine else "OFF", "ON" if dither else "OFF"]

func _process(delta: float) -> void:
	clock += delta
	pose(clock)

func pose(t: float) -> void:
	var angle := 0.21 + 0.46 * sin(t * 0.4)
	camera.position = Vector3(sin(angle)*13, 4.5 + 1.2*cos(t*0.53), cos(angle)*13)
	camera.fov = 48
	camera.look_at(Vector3(0, 3.14, 0))
	flag.rotation.y = 0.18*sin(3*t)
	for i in glints.size():
		glints[i].scale.x = 0.65 + 0.55*sin(2*t + i*3.4)

func _place(mesh: PrimitiveMesh, at: Vector3, color: String, parent: Node3D = self) -> MeshInstance3D:
	if not materials.has(color):
		var mat := ShaderMaterial.new()
		mat.shader = RETRO
		mat.set_shader_parameter("tint", Color(color))
		mat.set_shader_parameter("rgb_steps", 6.0)
		mat.set_shader_parameter("grid_height", 144.0)
		mat.set_shader_parameter("cell_size", 2.0)
		materials[color] = mat
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.material_override = materials[color]
	obj.position = at
	parent.add_child(obj)
	return obj

func _box(at: Vector3, size: Vector3, color: String, parent: Node3D = self) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _place(mesh, at, color, parent)

func _round(at: Vector3, bottom: float, top: float, h: float, color: String, sides := 12) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.rings = 0
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = h
	return _place(mesh, at, color)

func _lighting() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var gradient := ProceduralSkyMaterial.new()
	gradient.sky_top_color = Color("185cd0")
	gradient.sky_horizon_color = Color("ffbb82")
	gradient.sky_curve = 0.095
	gradient.ground_horizon_color = gradient.sky_horizon_color
	gradient.ground_bottom_color = gradient.sky_horizon_color
	sky.sky_material = gradient
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a1bdee")
	env.ambient_light_energy = 0.85
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34, -46, 0)
	sun.light_color = Color("ffdfb4")
	sun.light_energy = 2.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 38
	add_child(sun)

func _coast() -> void:
	_box(Vector3(0,-0.21,0), Vector3(560,0.4,560), "1689a0")
	materials["1689a0"].set_shader_parameter("roughness", 0.34)
	for i in 160:
		var at := Vector3(randf_range(-16,16), 0, randf_range(-12,14))
		var wave := _box(at, Vector3(randf_range(0.1,1.5),0.04,0.105), ["55c9c4","99e6dc","227a96"][i%3])
		wave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		glints.append(wave)
	for i in 30:
		var at := Vector3(sin(i*1.7),0,cos(i*1.7))*randf_range(24,38)
		_round(at,randf_range(4,9),0,randf_range(4,12),"75889c",6)
		at.y = randf_range(5.5,11)
		_box(at, Vector3(randf_range(3,9),0.23,1.2), "ffe4bf")
		_box(at+Vector3(1,0.31,0), Vector3(3,0.5,1), "ffe4bf")
	_round(Vector3(0,0.32,0),3.8,3.22,1.04,"514558")
	_round(Vector3(0,0.86,0),3.3,3.17,0.27,"8aaf4c")
	for i in 34:
		var a := TAU*i/34
		var r := randf_range(0.37,0.95)
		var pos := Vector3(sin(a),0,cos(a))*randf_range(3.27,3.9)
		var rock := _round(pos,r,r*0.65,r*1.8,["514558","736477","364055"][i%3],5)
		rock.rotation = Vector3(0.24*sin(i),a,0.26*cos(i))
	for p in [Vector3(-2.42,1,0),Vector3(-1.76,1,-1.7),Vector3(1.8,1,-1.5),Vector3(2.54,1,0.1)]:
		var h := randf_range(0.78,1.25)
		_round(p+Vector3.UP*0.5,0.11,0.08,1.2,WOOD)
		for i in 3:
			_round(p+Vector3.UP*(1.0+0.55*i)*h, (0.8-0.14*i)*h,0,1.47*h,["115959","167465","429452"][i],7)
	for i in 55:
		var a := randf()*TAU
		var p := Vector3(sin(a),0,cos(a))*randf_range(1.4,3.03)
		if absf(p.x)>1.1:
			p.y = 1.05
			_round(p,0.14,0.066,0.18,[GOLD,"b3d854",IVORY][i%3],5)

func _tower() -> void:
	_round(Vector3(0,1.17,0),1.28,1.19,0.4,INK)
	for i in 5:
		_round(Vector3(0,1.74+i*0.76,0),1.15-i*0.09,1.06-i*0.09,0.76,IVORY if i%2==0 else RED,16)
	for i in 3:
		var p := Vector3(0,2.0+i*1.25,1.12-i*0.15)
		if i == 0:
			_box(Vector3(0,1.68,1.16), Vector3(0.85,1.36,0.32),INK)
			_box(Vector3(0,1.63,1.34), Vector3(0.63,1.26,0.06),"267778")
			_box(Vector3(0,1.97,1.39), Vector3(0.42,0.31,0.05),GOLD)
			_box(Vector3(0.23,1.55,1.41), Vector3.ONE*0.085,GOLD)
			_box(Vector3(0,2.4,1.28), Vector3(1.12,0.11,0.55),RED)
			continue
		_box(p,Vector3(0.48,0.74,0.14),INK)
		_box(p+Vector3(0,0,0.08),Vector3(0.31,0.55,0.04),GOLD)
		_box(p+Vector3(0,0,0.11),Vector3(0.38,0.05,0.03),INK)
		_box(p+Vector3(0,-0.39,0),Vector3(0.59,0.09,0.31),INK)
	_round(Vector3(0,5.21,0),0.79,1.05,0.16,INK)
	_round(Vector3(0,5.32,0),1.07,1.07,0.12,RED)
	_round(Vector3(0,5.89,0),0.58,0.58,1.02,"ffbe47")
	materials["ffbe47"].set_shader_parameter("glow", 1.6)
	for i in 12:
		var p := Vector3(sin(i*TAU/12),0,cos(i*TAU/12))
		_round(p*0.59+Vector3.UP*5.89,0.042,0.042,1.08,INK,6)
		_round(p+Vector3.UP*5.59,0.03,0.03,0.44,INK,6)
	var rail := TorusMesh.new()
	rail.inner_radius = 0.96
	rail.outer_radius = 1.04
	_place(rail,Vector3.UP*5.81,INK)
	_round(Vector3.UP*6.41,0.85,0.85,0.12,INK)
	_round(Vector3.UP*6.75,0.87,0.1,0.59,RED)
	_round(Vector3.UP*7.37,0.046,0.046,0.78,INK)
	add_child(flag)
	flag.position = Vector3.UP*7.53
	_box(Vector3(0.15,0,0),Vector3(0.30,0.39,0.05), RED,flag)
	_box(Vector3(0.38,0,0),Vector3(0.16,0.39,0.05), IVORY,flag)
	_box(Vector3(0.71,0,0),Vector3(0.50,0.39,0.05), RED,flag)

func _pier() -> void:
	# One long face makes the perspective error easy to spot when A is pressed.
	_box(Vector3(0,0.85,6.2),Vector3(2.22,0.22,8.6),WOOD)
	var top := PlaneMesh.new()
	top.size = Vector2(2.22,8.6)
	var deck := _place(top,Vector3(0,1.02,6.2),"ffffff")
	var boards := Image.create(64,256,false,Image.FORMAT_RGB8)
	for y in 256:
		var plank := Color(["cd8654","efb174","ce8050","df965c"][int(y/16.0)%4])
		for x in 64:
			var color := plank.darkened(randf()*0.09)
			if x in [8,9,54,55] or (abs(x-32)<9 and (y-abs(x-32))%64<4):
				color = Color("fff1c7")
			if y%16 < 2 or (x in [4,59] and y%16 in [6,7]):
				color = Color("5d3840")
			boards.set_pixel(x,y,color)
	boards.generate_mipmaps()
	deck.material_override.set_shader_parameter("base_map", ImageTexture.create_from_image(boards))
	for side in [-1,1]:
		for i in 5:
			var base := Vector3(side*1.12,0,2.55+1.86*i)
			_round(base+Vector3.UP*0.65,0.12,0.12,1.73,WOOD,8)
			_round(base+Vector3.UP*1.47,0.14,0.14,0.12,IVORY,8)
			_round(base+Vector3.UP*1.58,0.14,0.14,0.12,RED,8)
