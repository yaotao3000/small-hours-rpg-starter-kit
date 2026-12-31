extends Control

const Art = preload("res://Art.gd")
const STEP := 80
const BOUNDS := Rect2i(0,0,16,9)
const DIR := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
var roads := {}
var garden := Art.texture("Garden")
var tiles := Art.texture("Tiles")
var painting := false
var brush := true
var status: Label
var hover := Vector2i(-1,-1)

func _ready() -> void:
	status = Art.badge(self,34,28,235)
	Art.badge(self,370,652,540).text = "Drag  Paint or erase     /     R  Reset"
	reset()

func reset() -> void:
	roads.clear()
	for y in range(1,8):
		for x in range(2,14):
			if ((y==1 and x>=4 and x<=7) or (x==4 and (y<=4 or y>=6))
					or (x==7 and y<=6) or (y==4 and x<=10) or (x==10 and y>=3 and y<=6)
					or (x==12 and y<=3) or (y==3 and x>=10 and x<=12) or (y==6 and x>=4)):
				roads[Vector2i(x,y)] = true
	painting = false
	queue_redraw()

# The atlas index is the bit set N=1, E=2, S=4, W=8.
func mask(cell: Vector2i) -> int:
	var bits := 0
	for i in range(4):
		if roads.has(cell+DIR[i]):
			bits |= 1 << i
	return bits

func _draw() -> void:
	draw_texture_rect(garden,Rect2(0,0,1280,720),false)
	for cell: Vector2i in roads:
		var index := mask(cell)
		var origin := Vector2i(index%4,index>>2)*20
		draw_texture_rect_region(tiles,Rect2(cell*STEP,Vector2.ONE*STEP),Rect2(origin,Vector2(20,20)))
	var sample := hover if BOUNDS.has_point(hover) else Vector2i(7,4)
	status.text = "NESW   /   Mask %02d" % mask(sample)
	if BOUNDS.has_point(hover):
		draw_rect(Rect2(hover*STEP,Vector2.ONE*STEP).grow(-2), Color("fff3c5"),false,4)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		reset()
	if event is InputEventMouse:
		hover = Vector2i((event.position / STEP).floor())
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			painting = event.pressed and BOUNDS.has_point(hover)
			brush = not roads.has(hover)
		if event is InputEventMouseMotion and not (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
			painting = false
		if painting and BOUNDS.has_point(hover):
			if brush:
				roads[hover] = true
			else:
				roads.erase(hover)
		queue_redraw()
