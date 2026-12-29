# Small Hours Universal Game Asset SDK v2.3.0 (MIT) · Catalog & Docs: https://small-hours-assets.vercel.app/
class_name SmallHoursSpriteAdapter
extends RefCounted
## Non-destructive 2D helpers. Atlas regions share one texture and its import settings.

## Cut whole cells in row-major order. Partial edges are ignored, invalid cells give [].
static func slice_grid(tex: Texture2D, cell_size: Vector2i) -> Array[AtlasTexture]:
	var cells: Array[AtlasTexture] = []
	if not tex or cell_size.x <= 0 or cell_size.y <= 0:
		return cells
	for y in range(0,tex.get_height()-cell_size.y+1,cell_size.y):
		for x in range(0,tex.get_width()-cell_size.x+1,cell_size.x):
			var cell := AtlasTexture.new()
			cell.atlas = tex
			cell.region = Rect2(Vector2(x,y),Vector2(cell_size))
			# Clamp bilinear samples to the cell rather than bleeding neighboring tiles.
			cell.filter_clip = true
			cells.append(cell)
	return cells

## Return a looping animation with no extra default track. Invalid fps becomes 1.
static func build_sprite_frames(tex: Texture2D, cell_size: Vector2i, fps := 12.0, anim_name := "idle") -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.rename_animation("default",anim_name)
	frames.set_animation_speed(anim_name,maxf(fps,1))
	frames.set_animation_loop(anim_name,true)
	for cell in slice_grid(tex,cell_size):
		frames.add_frame(anim_name,cell)
	return frames

## Set sampling on the drawing node. An explicit bool overrides the filename heuristic.
## Linear interpolates painted gradients, nearest keeps pixel silhouettes intact.
static func apply_filter(target: CanvasItem, tex: Texture2D, pixel_art: Variant = null) -> void:
	var pixel := "pixel" in tex.resource_path.to_lower() if tex else false
	if pixel_art is bool:
		pixel = pixel_art
	target.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if pixel else CanvasItem.TEXTURE_FILTER_LINEAR

## Return a 224 px square with a circular masked 184 px portrait beneath the rim.
## Anchor fractions preserve the opening as the parent is resized.
static func frame_portrait(tex: Texture2D, frame_tex: Texture2D, pixel_art: Variant = null) -> Control:
	var holder := Control.new()
	holder.size = Vector2(224,224)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for image in [tex,frame_tex]:
		var layer := TextureRect.new()
		layer.texture = image
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		holder.add_child(layer)
		layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if holder.get_child_count() == 1:
			# Crop the longer texture axis before applying the circular UV mask.
			# KEEP_ASPECT_COVERED alone also crops the shader UVs into an ellipse.
			if tex and tex.get_width() != tex.get_height():
				var square := AtlasTexture.new()
				square.atlas = tex
				var edge := minf(tex.get_width(),tex.get_height())
				var extent := Vector2.ONE * edge
				square.region = Rect2((tex.get_size()-extent)*0.5,extent)
				layer.texture = square
			layer.stretch_mode = TextureRect.STRETCH_SCALE
			layer.anchor_left = 20.0/224
			layer.anchor_top = layer.anchor_left
			layer.anchor_right = 1.0-layer.anchor_left
			layer.anchor_bottom = layer.anchor_right
			var mask := ShaderMaterial.new()
			mask.shader = Shader.new()
			mask.shader.code = """
shader_type canvas_item;
uniform vec2 uv_extent = vec2(1.0);
void fragment() {
	vec2 point = (UV - vec2(0.5)) / uv_extent;
	COLOR.a *= 1.0 - smoothstep(0.49, 0.5, length(point));
}
"""
			if layer.texture is AtlasTexture and tex != layer.texture:
				mask.set_shader_parameter("uv_extent",layer.texture.get_size()/tex.get_size())
			layer.material = mask
			apply_filter(layer,tex,pixel_art)
	return holder

## Add far-to-near, horizontally repeating layers at world origin. Return handles for
## scroll_offset or autoscroll. An active Camera2D drives the relative scroll speeds.
static func setup_parallax_backdrop(parent: Node, textures: Array[Texture2D], pixel_art: Variant = null) -> Array[Parallax2D]:
	var layers: Array[Parallax2D] = []
	for i in textures.size():
		var tex := textures[i]
		if not tex:
			continue
		var layer := Parallax2D.new()
		layer.scroll_scale = Vector2.ONE * (i+1.0)/(textures.size()+1.0)
		layer.repeat_size.x = tex.get_width()
		layer.z_index = i-textures.size()
		parent.add_child(layer)
		var sprite := Sprite2D.new()
		sprite.centered = false
		sprite.texture = tex
		apply_filter(sprite,tex,pixel_art)
		layer.add_child(sprite)
		layers.append(layer)
	return layers
