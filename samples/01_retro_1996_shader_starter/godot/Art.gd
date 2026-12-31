extends RefCounted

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

static func badge(parent: Node, x: int, y: int, width: int) -> Label:
	var panel := ColorRect.new()
	panel.color = Color("211b39e8")
	panel.position = Vector2(x, y)
	panel.size = Vector2(width, 46)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(panel)
	var label := Label.new()
	label.size = panel.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color("fff0cd"))
	panel.add_child(label)
	return label
