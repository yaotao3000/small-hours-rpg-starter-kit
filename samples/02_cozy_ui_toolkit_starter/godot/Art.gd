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
