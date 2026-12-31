extends "res://Art.gd"

const CRUSH_SECONDS := 1.4
const TURNS := 1.0
const FINISH := Color("4affad")
const CRUSH := Rect2(796, 328, 210, 68)
const HEAT := Rect2(1016, 328, 210, 68)
const BREW := Rect2(796, 519, 430, 70)
const RESET := Rect2(796, 600, 430, 58)
const LABELS := ["Mint", "Sun cap", "Rose"]

var room := texture("Room")
var elixir := texture("Elixir")
var spoon := texture("Spoon")
var bottle := texture("Bottle")
var herbs := [texture("Mint"), texture("Cap"), texture("Rose")]
var chosen := [false, false, false]
var hot := false
var crushing := false
var holding_space := false
var tracking := false
var bottled := false
var fine := 0.0
var blend := 0.0
var angle := 0.0
var arc := 0.0
var clock := 0.0

func tile(i: int) -> Rect2:
	return Rect2(796 + 146 * i, 132, 138, 116)

func full() -> bool:
	return not chosen.has(false)

func can_brew() -> bool:
	return hot and full() and fine >= 1 and blend >= 1

func clear_mix() -> void:
	hot = false
	tracking = false
	crushing = false
	bottled = false
	arc = 0
	fine = 0
	blend = 0

# T771's shortest arc in the elliptical pool. A jump or the hub breaks the stroke.
func stir(point: Vector2) -> void:
	var p := (point - Vector2(376, 352)) / Vector2(216, 88)
	if p.length_squared() < 0.035 or p.length_squared() > 1.7:
		tracking = false
		return
	var next := p.angle()
	var delta := angle_difference(angle, next)
	if tracking and absf(delta) < deg_to_rad(86):
		arc += delta
	blend = clampf(absf(arc) / (TAU * TURNS), 0, 1)
	angle = next
	tracking = true

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		holding_space = false
		crushing = false
		tracking = false

func _input(event: InputEvent) -> void:
	var key := KEY_NONE
	var point := Vector2(-1, -1)
	if event is InputEventKey and not event.echo:
		key = event.keycode
		if key == KEY_SPACE:
			holding_space = event.pressed
		if not event.pressed:
			return
	elif event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT and not crushing and full() and fine >= 1 and hot and blend < 1:
			stir(event.position)
		else:
			tracking = false
		return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		tracking = false
		crushing = false
		if not event.pressed:
			return
		point = event.position
	else:
		return
	if RESET.has_point(point) or key == KEY_R:
		chosen.fill(false)
		clear_mix()
		return
	if bottled:
		return
	for i in 3:
		if tile(i).has_point(point):
			chosen[i] = not chosen[i]
			clear_mix()
	if CRUSH.has_point(point):
		crushing = true
	if HEAT.has_point(point) or key == KEY_H:
		hot = not hot
		tracking = false
	if can_brew() and (BREW.has_point(point) or key == KEY_B):
		bottled = true
	elif full() and fine >= 1 and hot and blend < 1 and point.x >= 0:
		stir(point)

func _process(delta: float) -> void:
	clock += delta
	if full() and (crushing or holding_space):
		fine = minf(1, fine + delta / CRUSH_SECONDS)
	queue_redraw()

func hint() -> String:
	if bottled: return "Masterwork"
	if not full(): return "Pick all three ingredients"
	if fine < 1: return "Hold Crush until fine"
	if not hot: return "Turn on the heat"
	if blend < 1: return "Drag a circle in the potion"
	return "Ready to bottle"

func _draw() -> void:
	sprite(room, 0, 0)
	var liquid := Color("879dff")
	if chosen[0]: liquid = liquid.lerp(MINT, 0.45)
	if chosen[1]: liquid = liquid.lerp(GOLD, 0.35)
	if chosen[2]: liquid = liquid.lerp(Color("ff70dd"), 0.8)
	draw_texture_rect(elixir, Rect2(160, 264, 436, 180), false, liquid.lerp(FINISH, blend))
	if hot:
		for i in 9:
			var flame := 25 + 12 * sin(clock * 10 + i * 4)
			box(280 + i * 22, 655 - flame, 20, flame, ROSE)
			box(284 + i * 22, 664 - flame, 12, flame - 11, GOLD)
	for i in 16:
		var t := fmod(i * 0.381 + clock * (0.75 if hot else 0.22), 1)
		var x := 376 + 172 * sin(i * 9 + t * 0.5)
		var y := 367 - 112 * t + 29 * cos(i * 7)
		var side := 4 + 9 * (1 - t)
		box(x, y, side, side, CREAM if i % 2 == 0 else BLUE)
		if blend > 0.5: box(x - 4, y + 3, side + 8, 4, CREAM)
	var a := angle if tracking else clock * 0.9
	sprite(spoon, 360 + 133 * cos(a), 160 + 52 * sin(a))
	if bottled:
		sprite(bottle, 228, 130 + 10 * sin(clock * 3))
		panel(Rect2(137, 477, 478, 84), PLUM, GOLD)
		text(376, 519, "MASTERWORK", 42, GOLD)
	panel(Rect2(766, 28, 490, 658), PLUM, GOLD)
	text(1011, 63, "09    /    COZY ALCHEMY", 21, GOLD)
	text(1011, 103, "Meadow Heart", 40, CREAM)
	for i in 3:
		var r := tile(i)
		var edge := MINT if chosen[i] else LINE
		panel(r, MINT if chosen[i] else INK, CREAM if r.has_point(get_local_mouse_position()) else edge)
		sprite(herbs[i], r.get_center().x - 33, 143, 3)
		text(r.get_center().x, 221, LABELS[i], 22, INK if chosen[i] else CREAM)
	text(1011, 275, "Fineness    %d%%" % floori(fine * 100), 23, CREAM)
	box(800, 296, 422, 18, INK)
	box(800, 296, fine * 422, 18, GOLD)
	button(CRUSH, "Hold Crush", GOLD, full() and fine < 1)
	button(HEAT, "Heat   ON" if hot else "Heat   OFF", ROSE if hot else BLUE, not bottled)
	text(1011, 428, "Stir    %d%%" % floori(blend * 100), 23, CREAM)
	box(800, 450, 422, 18, INK)
	box(800, 450, blend * 422, 18, MINT)
	text(1011, 492, hint(), 25, GOLD if bottled else MINT)
	button(BREW, "Bottled!" if bottled else "Brew Meadow Heart", MINT, can_brew() and not bottled)
	button(RESET, "Reset", CREAM)
