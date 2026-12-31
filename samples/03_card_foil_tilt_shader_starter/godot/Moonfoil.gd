extends Node3D

const Art = preload("res://Art.gd")
var card := MeshInstance3D.new()
var material := ShaderMaterial.new()
var tilt := Vector2.ZERO
var velocity := Vector2.ZERO
var foil := true
var target := Vector2.ZERO
var status: Label

func _ready() -> void:
	var camera := Camera3D.new()
	camera.fov = 35
	camera.position.z = 8
	add_child(camera)
	var sky := MeshInstance3D.new()
	var backdrop := QuadMesh.new()
	var height := 2.0 * 16.0 * tan(deg_to_rad(camera.fov * 0.5))
	backdrop.size = Vector2(height * 16.0/9.0,height)
	sky.mesh = backdrop
	var sky_paint := StandardMaterial3D.new()
	sky_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sky_paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sky_paint.albedo_texture = Art.texture("Orbit")
	sky.material_override = sky_paint
	camera.add_child(sky)
	sky.position.z = -16
	var quad := QuadMesh.new()
	quad.size = Vector2(2.91,4.1)
	card.mesh = quad
	card.position.y = 0.14
	material.shader = preload("res://Foil.gdshader")
	material.set_shader_parameter("face", Art.texture("Arcana"))
	card.material_override = material
	add_child(card)
	var hud := CanvasLayer.new()
	add_child(hud)
	status = Art.badge(hud, 445, 652, 390)
	status.text = "Move to tilt    /    Click  ·  Foil ON"

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		target = (event.position / Vector2(640,360) - Vector2.ONE).limit_length()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		foil = not foil
		material.set_shader_parameter("foil", foil)
		status.text = "Move to tilt    /    Click  ·  Foil " + ("ON" if foil else "OFF")

# Integrate a damped spring in fixed steps to keep it stable on slow frames.
func _physics_process(delta: float) -> void:
	velocity += ((target-tilt)*110.0 - velocity*14.0) * delta
	tilt += velocity*delta
	card.rotation = Vector3(tilt.y*0.38,tilt.x*0.53,-tilt.x*0.08)
	material.set_shader_parameter("tilt", tilt)
