# Optional, self-contained MIT preview. F6 to run. Press 1 for wind and 2 for water.
extends Node2D
const WIND = preload("cozy_2d_wind_foliage.gdshader")
const WATER = preload("cozy_2d_pixel_water.gdshader")
var trees: Array[Sprite2D] = []
var pond := ColorRect.new()
var wind_material := ShaderMaterial.new()
var wind_on := true
var water_on := true

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fit()
	get_viewport().size_changed.connect(_fit)
	var sky := Image.create(256, 144, false, Image.FORMAT_RGBA8)
	for y in 94:
		var tint := Color("755da1").lerp(Color("ffbc81"), minf(1.0, floor(y / 4.0) / 17.0))
		sky.fill_rect(Rect2i(0, y, 256, 1), tint)
	for y in range(-15,16):
		var w := roundi(sqrt(225.0 - y*y))
		sky.fill_rect(Rect2i(171-w, 46+y, 2*w+1, 1), Color("fff3c4"))
	for x in 256:
		var crest := roundi(62 + 10*sin(x*0.083) + 5*cos(x*0.13))
		sky.fill_rect(Rect2i(x, crest, 1, 92-crest), Color("735175"))
		var hill := roundi(76 + 8*cos(x*0.041))
		sky.fill_rect(Rect2i(x, hill, 1, 94-hill), Color("323454"))
	sky.fill_rect(Rect2i(0,94,256,50), Color("255477"))
	_sprite(sky, Vector2.ZERO)
	wind_material.shader = WIND
	wind_material.set_shader_parameter("sway_px", 4.0)
	for x in [1, 18, 44, 78, 111, 180, 212, 227]:
		var pine := Image.create(36, 60, false, Image.FORMAT_RGBA8)
		pine.fill_rect(Rect2i(17, 28, 3, 32), Color("1b263d"))
		for tier in 4:
			for y in range(19):
				var w := int(y * (0.39 + tier*0.09))
				var row := 3 + tier*10 + y
				pine.fill_rect(Rect2i(18-w, row, 2*w+1, 1), Color("173347"))
				pine.fill_rect(Rect2i(18-w, row, w+1, 1), Color("325558"))
				pine.set_pixel(18-w, row, Color("98ac6e"))
		var tree := _sprite(pine, Vector2(x-6, 34))
		tree.scale = Vector2.ONE * (0.5 + (x%7)*0.1)
		tree.position.y = 94 - 60 * tree.scale.y
		tree.material = wind_material
		trees.append(tree)
	pond.size = Vector2(256, 50)
	pond.position.y = 94
	var water_material := ShaderMaterial.new()
	water_material.shader = WATER
	water_material.set_shader_parameter("grid", pond.size)
	water_material.set_shader_parameter("reflection", 0.82)
	pond.material = water_material
	add_child(pond)

func _sprite(image: Image, pos: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.position = pos
	add_child(sprite)
	return sprite

func _fit() -> void:
	var size := get_viewport_rect().size
	scale = Vector2.ONE * minf(size.x / 256.0, size.y / 144.0)
	position = ((size - Vector2(256,144)*scale)*0.5).floor()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1:
			wind_on = not wind_on
			for tree in trees:
				tree.material = wind_material if wind_on else null
		if event.keycode == KEY_2:
			water_on = not water_on
			pond.visible = water_on
