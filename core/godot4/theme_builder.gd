class_name SmallHoursThemeBuilder
extends RefCounted
## Builds Godot 4 StyleBoxTexture resources directly from Small Hours nine-slice
## margin tuples (left, top, right, bottom) — shared by Free & Complete UI kits.

## Build a legacy style from a texture path and four LTRB source cuts.
## Use SmallHoursThemeEngine.style for repeated requests that can share a cache.
static func make_nine_slice(texture_path: String, left: int, top: int, right: int, bottom: int) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	var tex := load(texture_path) as Texture2D
	if tex != null:
		box.texture = tex
	box.texture_margin_left = float(left)
	box.texture_margin_top = float(top)
	box.texture_margin_right = float(right)
	box.texture_margin_bottom = float(bottom)
	return box
