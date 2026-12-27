extends Control
## Canvas helpers for the original 1920 × 1080 tavern and SDK examples.

const TITLE := preload("res://fonts/Almendra-Bold.ttf")
const BODY := preload("res://fonts/Alice-Regular.ttf")
const UI := preload("res://fonts/Lato-Bold.ttf")
const CREAM := "fff0c5"
const GOLD := "ffcf71"
const INK := "40201b"
const SHADOW := "241017"
const PATH := "res://ui_kit/"

## Resolve a UI stem or project-relative extensionless key to its imported PNG texture.
func texture(key: String) -> Texture2D:
	var path := PATH + key if "/" not in key else "res://" + key
	return load(path + ".png") as Texture2D

## Parent node and assign its x, y, width and height. Decorative controls pass clicks through.
func place(parent: Node, node: Control, x: float, y: float, w: float, h: float) -> void:
	parent.add_child(node)
	node.position = Vector2(x,y)
	node.size = Vector2(w,h)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE

## Return an image rectangle at x/y sized w by h. An empty key reserves space for later assignment.
func pic(parent: Node, key: String, x: float, y: float, w: float, h: float) -> TextureRect:
	var node := TextureRect.new()
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if key: node.texture = texture(key)
	place(parent, node, x,y,w,h)
	return node

## Return a square, s-pixel starter icon by filename stem.
func icon(parent: Node, key: String, x: float, y: float, s: float) -> TextureRect:
	return pic(parent, "icons_64x64/" + key, x,y,s,s)

## Return a stretchable panel at x/y. mx and my are symmetric source cuts, independent of size.
## An optional shadow uses the same slices so corners align at every width.
func box(parent: Node, key: String, x: float, y: float, w: float, h: float, mx := 44, my := 44, shadow := true) -> NinePatchRect:
	if shadow:
		var under := box(parent,key,x+1,y+6,w,h,mx,my,false)
		under.self_modulate = Color(0.045,0.015,0.022,0.68)
	var node := NinePatchRect.new()
	node.texture = texture(key)
	node.patch_margin_left = mx
	node.patch_margin_right = mx
	node.patch_margin_top = my
	node.patch_margin_bottom = my
	place(parent,node,x,y,w,h)
	return node

## Return a vertically centered label for value. Geometry uses design pixels.
## sz, tint, font, centered and stroke control the type treatment.
func words(parent: Node, value: String, x: float, y: float, w: float, h: float, sz: int, tint := CREAM, font: Font = BODY, centered := false, stroke := 0) -> Label:
	var node := Label.new()
	node.text = value
	node.add_theme_font_override("font",font)
	node.add_theme_font_size_override("font_size",sz)
	node.add_theme_color_override("font_color",Color(tint))
	if stroke:
		node.add_theme_color_override("font_outline_color",Color(SHADOW))
		node.add_theme_constant_override("outline_size",stroke)
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if centered: node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	place(parent,node,x,y,w,h)
	return node

## Return a transparent button over the given rectangle and connect action to pressed.
## Keep the focus ring visible for keyboard users.
func hit(parent: Node, x: float, y: float, w: float, h: float, action: Callable) -> Button:
	var node := Button.new()
	for state in ["normal","pressed","hover","disabled","hover_pressed"]:
		node.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(9)
	focus.border_color = Color(CREAM)
	node.add_theme_stylebox_override("focus",focus)
	node.focus_mode = Control.FOCUS_ALL
	place(parent,node,x,y,w,h)
	node.mouse_filter = Control.MOUSE_FILTER_STOP
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.pressed.connect(action)
	return node

## Return a framed hit target with a gold or stone treatment. Reserve room for an optional emblem.
## sz controls the caption size, while w and h control the outer frame.
func button(parent: Node, value: String, x: float, y: float, w: float, h: float, action: Callable, gilded := false, sz := 22, emblem := "") -> Button:
	var node := hit(parent,x,y,w,h,action)
	var kind := "gold" if gilded else "stone"
	for state in ["normal","pressed","hover","disabled","hover_pressed"]:
		var skin := StyleBoxTexture.new()
		skin.texture = texture("button_" + kind + "_" + ("pressed" if state=="hover_pressed" else state))
		for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
			skin.set_texture_margin(side,19 if side in [SIDE_LEFT,SIDE_RIGHT] else 14)
			skin.set_content_margin(side,48 if emblem and side == SIDE_LEFT else 26 if emblem and side == SIDE_RIGHT else 0)
		node.add_theme_stylebox_override(state,skin)
	var color := Color(INK if gilded else CREAM)
	for s in ["font_color","font_hover_color","font_focus_color","font_pressed_color","font_hover_pressed_color"]:
		node.add_theme_color_override(s,color)
	node.add_theme_color_override("font_disabled_color",Color("c2b3a1"))
	node.add_theme_font_override("font",UI if sz<22 else BODY)
	node.add_theme_font_size_override("font_size",sz)
	if emblem:
		node.icon = texture("icons_64x64/" + emblem)
		node.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		node.add_theme_constant_override("icon_max_width",36)
		node.add_theme_constant_override("h_separation",10)
	node.text = value
	return node

## Place character who inside an s-pixel square. Scale the rim and face together.
func portrait(parent: Node, who: String, x: float, y: float, s: float) -> void:
	var pad := roundf(s * 0.09)
	pic(parent,"art/"+who,x+pad,y+pad,s-2*pad,s-2*pad)
	pic(parent,"portrait_frame",x,y,s,s)

## Draw a one-pixel separator at x/y with width w and an HTML color.
func rule(parent: Node, x: float, y: float, w: float, color: String) -> void:
	var node := ColorRect.new()
	node.color = Color(color)
	place(parent,node,x,y,w,1)
