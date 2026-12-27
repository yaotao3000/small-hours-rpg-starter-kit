extends "res://widgets.gd"
## Common showcase furniture. The top 108 design pixels are reserved for hub navigation.
## Controls live in the same 1920 × 1080 canvas as the original tavern.

const MUTED := "b7c9c1"
const JADE := "84e0bb"
const PANEL := "152626"
const EDGE := "506159"

## Build an inset surface. A small radius keeps adjacent columns visually aligned.
func surface(fill: String, border: String, radius := 12) -> StyleBoxFlat:
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(fill)
	skin.border_color = Color(border)
	skin.set_border_width_all(2)
	skin.set_corner_radius_all(radius)
	return skin

## Draw a non-interactive panel at design coordinates. Return it as a local origin.
func card(parent: Node, x: int, y: int, w: int, h: int, fill := PANEL, border := EDGE) -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel",surface(fill,border))
	place(parent,panel,x,y,w,h)
	return panel

## Short, high-contrast labels distinguish controls from decorative display type.
func caption(parent: Node, value: String, x: int, y: int, w: int, color := MUTED, sz := 21) -> Label:
	return words(parent,value,x,y,w,34,sz,color,UI)

## Bind a keyboard-focusable action with visible hover, pressed and focus states.
func chip(parent: Node, value: String, x: int, y: int, w: int, action: Callable, active := false) -> Button:
	var node := hit(parent,x,y,w,54,action)
	node.text = value
	node.add_theme_font_override("font",UI)
	node.add_theme_font_size_override("font_size",21)
	node.add_theme_stylebox_override("normal",surface("624522" if active else "213535","dca85e" if active else EDGE,9))
	node.add_theme_stylebox_override("hover",surface("35504b",JADE,9))
	node.add_theme_stylebox_override("pressed",surface("473723",GOLD,9))
	node.add_theme_color_override("font_color",Color(GOLD if active else CREAM))
	return node

## Set title and supporting text above the example, leaving room for local actions.
func heading(value: String, sub: String) -> void:
	pic(self,"art/tavern",0,0,1920,1080).modulate = Color(0.22,0.25,0.26)
	words(self,value,70,126,1270,76,58,CREAM,TITLE)
	caption(self,sub,74,199,1500)

## Wrap 3D in an independent world. Two vault props must not share a camera or lights.
func showroom(x: int, y: int, w: int, h: int) -> SmallHoursStage3D:
	card(self,x-3,y-3,w+6,h+6,PANEL,"997849")
	var container := SubViewportContainer.new()
	place(self,container,x,y,w,h)
	container.mouse_filter = Control.MOUSE_FILTER_STOP
	container.stretch = true
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	container.add_child(viewport)
	var stage := SmallHoursStage3D.new()
	viewport.add_child(stage)
	return stage

## Release old controls synchronously so a replacement never inherits their focus.
func clear_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
