extends Control

# A clean CLI checkout has no .godot import cache yet. Exports use the imported texture.
static func texture(id: String) -> Texture2D:
	var path := "res://art/" + id + ".png"
	var metadata := ConfigFile.new()
	if not FileAccess.file_exists(path) or (metadata.load(path+".import") == OK
			and FileAccess.file_exists(metadata.get_value("remap", "path", ""))):
		return load(path) as Texture2D
	var image := Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		push_error("Cannot decode " + path)
		return null
	return ImageTexture.create_from_image(image)

const INK := Color("1c1730")
const PLUM := Color("302545")
const CREAM := Color("ffefcc")
const GOLD := Color("ffc25c")
const ROSE := Color("ff867a")
const MINT := Color("78e8b8")
const SOFT := Color("ccc0da")
const BLUE := Color("72d4ff")
const LINE := Color("685274")

func sprite(tex: Texture2D, x: float, y: float, factor := 4.0) -> void:
	draw_texture_rect(tex, Rect2(Vector2(x, y).round(), tex.get_size() * factor), false)

func box(x: float, y: float, w: float, h: float, color: Color) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(x, y, w, h), color)

func text(x: float, y: float, value: String, px: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var baseline := y + (font.get_ascent(px) - font.get_descent(px)) * 0.5
	draw_string(font, Vector2(x - 320, baseline).round(), value, HORIZONTAL_ALIGNMENT_CENTER, 640, px, color)

func slab(area: Rect2, color: Color) -> void:
	draw_rect(area.grow_individual(-8, 0, -8, 0), color)
	draw_rect(area.grow_individual(0, -8, 0, -8), color)
	draw_rect(area.grow(-4), color)

func panel(area: Rect2, fill: Color, edge: Color) -> void:
	slab(Rect2(area.position + Vector2(0, 5), area.size), INK)
	slab(area, INK)
	slab(area.grow(-4), edge)
	slab(area.grow(-8), fill)

func button(area: Rect2, label: String, color: Color, enabled := true) -> void:
	var face := color if enabled else LINE
	var hot := enabled and area.has_point(get_local_mouse_position())
	panel(area, face, Color.WHITE if hot else face.lerp(CREAM, 0.36))
	text(area.get_center().x, area.get_center().y, label, 27, INK if enabled else SOFT)
