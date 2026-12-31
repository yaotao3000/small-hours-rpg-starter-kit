extends Control

const Art = preload("res://Art.gd")
const HOURS := [0, 5, 7, 11, 16, 19, 21, 24]
const LIGHT := ["43468b","6763a1","ffafa1","fffefe","fffedc","ff997c","6a5a9d","43468b"]
var hour := 15.0
var rain := false
var paused := false
var elapsed := 0.0
var clock: Label
var valley := Art.texture("Valley")
var windows := Art.texture("Lights")

func _ready() -> void:
	clock = Art.badge(self,32,32,236)
	Art.badge(self,347,648,586).text = "Click  Weather     /     Space  Pause     /     ←  →  Hour"

func light_at(h: float) -> Color:
	for i in range(1,HOURS.size()):
		if h <= HOURS[i]:
			var t := smoothstep(HOURS[i-1],HOURS[i],h)
			return Color(LIGHT[i-1]).lerp(Color(LIGHT[i]),t)
	return Color(LIGHT[0])

func _process(delta: float) -> void:
	elapsed += delta
	if not paused:
		hour = fposmod(hour+delta*0.5,24)
	clock.text = "%02d:%02d     /     %s%s" % [int(hour), int(hour*60)%60,
		"Rain" if rain else "Petals", "  II" if paused else ""]
	queue_redraw()

func _draw() -> void:
	var area := Rect2(0,0,1280,720)
	var light := light_at(hour)
	draw_texture_rect(valley,area,false,light)
	draw_texture_rect(windows,area,false,Color(1,1,1,1-smoothstep(0.34,0.79,light.g)))
	for i in range(98 if rain else 48):
		var y := fposmod(i*171+elapsed*(540+i%7*21 if rain else 41+i%7*5),740)-10
		var x := fposmod(i*341-y*0.28+(0.0 if rain else sin(elapsed*1.7+i)*49),1280)
		if rain:
			draw_line(Vector2(x,y),Vector2(x-6,y+21),Color("c7edffba"),2)
		else:
			draw_rect(Rect2(x,y,10,6),Color("ffa5ba"))
			draw_rect(Rect2(x+4,y-3,8,6),Color("ffdfd4"))

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		rain = not rain
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: paused = not paused
			KEY_LEFT: hour = fposmod(hour-1,24)
			KEY_RIGHT: hour = fposmod(hour+1,24)
