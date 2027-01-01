extends "res://Art.gd"

const HAT_XP := 100
const FEED_XP := 30
const BRUSH_XP := 30
const FETCH_XP := 40
const SWIPE_PIXELS := 200.0
const FETCH_TIME := 2.4
const RESET := Rect2(799, 597, 421, 61)
const FUR := Rect2(207, 227, 342, 290)
enum Mode { REST, EAT, BRUSH, FETCH }

var room := texture("Room")
var face := texture("Face")
var smile := texture("Smile")
var body := texture("Body")
var tail := texture("Tail")
var hat := texture("Hat")
var heart := texture("Heart")
var icons := [texture("Food"), texture("Brush"), texture("Ball")]
var mode := Mode.REST
var xp := 0
var reward := 0
var dragging := false
var clock := 0.0
var elapsed := 0.0
var start_x := 0.0
var stroke := 0.0
var joy := 0.0
var cursor := Vector2.ZERO

func action(i: int) -> Rect2:
	return Rect2(799, 239 + i * 88, 421, 76)

func bond(points: int) -> void:
	reward = mini(points, HAT_XP - xp)
	xp += reward
	joy = 1.6

func cancel_stroke() -> void:
	dragging = false
	stroke = 0

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		cancel_stroke()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		cursor = event.position
		if not dragging: return
		if not FUR.has_point(cursor):
			cancel_stroke()
			return
		stroke = clampf(absf(cursor.x - start_x) / SWIPE_PIXELS, 0, 1)
		if stroke >= 1:
			cancel_stroke()
			mode = Mode.REST
			bond(BRUSH_XP)
		return
	var reset_key: bool = event is InputEventKey and event.pressed and event.keycode == KEY_R
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		cursor = event.position
		if not event.pressed:
			cancel_stroke()
			return
	elif not reset_key: return
	if reset_key or RESET.has_point(cursor):
		mode = Mode.REST
		xp = 0
		reward = 0
		clock = 0
		elapsed = 0
		joy = 0
		cancel_stroke()
		return
	if mode == Mode.FETCH or mode == Mode.EAT: return
	if action(0).has_point(cursor):
		mode = Mode.EAT
		elapsed = 0
		bond(FEED_XP)
	elif action(1).has_point(cursor):
		mode = Mode.BRUSH
	elif action(2).has_point(cursor):
		mode = Mode.FETCH
		elapsed = 0
		joy = 0
	elif mode == Mode.BRUSH and FUR.has_point(cursor):
		start_x = cursor.x
		dragging = true

func _process(delta: float) -> void:
	clock += delta
	elapsed += delta
	joy = maxf(0, joy - delta)
	if mode == Mode.FETCH and elapsed >= FETCH_TIME:
		mode = Mode.REST
		bond(FETCH_XP) # Credit the return, never the throw.
	if mode == Mode.EAT and elapsed >= 1.2: mode = Mode.REST
	queue_redraw()

func _draw() -> void:
	sprite(room, 0, 0)
	draw_mochi()
	var dressed := xp >= HAT_XP
	panel(Rect2(767, 27, 485, 658), PLUM, GOLD)
	text(1010, 70, "11    /    PET COMPANION", 23, GOLD)
	text(1010, 119, "Mochi   ·   Lv " + ("2" if dressed else "1"), 41, CREAM)
	sprite(heart, 807, 153, 2)
	text(933, 168, "Heart Bond", 25, ROSE)
	text(1129, 168, "%d / %d XP" % [xp, HAT_XP], 24, CREAM)
	box(805, 194, 410, 22, INK)
	box(805, 194, 410.0 * xp / HAT_XP, 22, ROSE)
	var ready_now := mode == Mode.REST or mode == Mode.BRUSH
	for i in 3:
		var r := action(i)
		button(r, ["Feed", "Brush", "Toss ball"][i], [MINT, GOLD, BLUE][i], ready_now)
		var icon: Texture2D = icons[i]
		var size_factor: float = [1.8, 1.55, 2.6][i]
		sprite(icon, 861 - icon.get_width()*size_factor/2, r.get_center().y - icon.get_height()*size_factor/2, size_factor)
		text(1152, r.get_center().y, "+" + str([FEED_XP, BRUSH_XP, FETCH_XP][i]), 24, INK if ready_now else SOFT)
	var hint := "+%d Heart Bond" % reward if joy > 0 and reward > 0 else "Pick a care action"
	match mode:
		Mode.BRUSH: hint = "Swipe across Mochi"
		Mode.FETCH: hint = "Go get it!" if elapsed < 1.35 else "Bring it back!"
		Mode.EAT: hint = "Salmon bites!"
	text(1010, 527, hint, 29, MINT)
	text(1010, 566, "Sun hat unlocked!" if dressed else "Lv 2 unlocks a sun hat", 23, GOLD if dressed else SOFT)
	button(RESET, "Reset", CREAM)

func draw_mochi() -> void:
	var eating := mode == Mode.EAT
	var fetching := mode == Mode.FETCH
	var t := elapsed / FETCH_TIME if fetching else 0.0
	var run := smoothstep(0, 1, 1 - absf(t - 0.58) / 0.42)
	var x := 378 + 124 * run
	var hop := absf(sin(t * 6 * PI)) * 49
	var y := 175 - hop + 5 * sin(clock * 3)
	if eating: y += 23 * (1 - cos(elapsed * PI * 5))
	sprite(tail, x + 67 + 11 * sin(clock * 4), 303 - hop)
	sprite(body, x - 140, 357 - hop)
	var happy := joy > 0 or dragging or fmod(clock, 3.7) < 0.13
	sprite(smile if happy else face, x - 192, y)
	if xp >= HAT_XP: sprite(hat, x - 124, y - 36)
	if eating: sprite(icons[0], x - 76, 470)
	if fetching:
		var flight := clampf(t / 0.58, 0, 1)
		var bx := 88 + 414 * flight if t < 0.58 else x
		var by := 515 - 296 * sin(flight * PI) - 106 * flight if t < 0.58 else y + 249
		sprite(icons[2], bx - 40, by - 40)
	if mode == Mode.BRUSH:
		panel(Rect2(188, 579, 380, 68), PLUM, GOLD)
		text(378, 606, "Cheek to cheek", 25, CREAM)
		box(210, 626, 336 * stroke, 9, MINT)
		sprite(icons[1], cursor.x - 48 if dragging else 233.0, cursor.y - 30 if dragging else 316.0, 3)
	if joy > 0:
		for i in 3:
			sprite(heart, 113 + i*210 + 16*sin(clock*5+i), 57 + joy*76 - (80 if i == 1 else 0), 3)
