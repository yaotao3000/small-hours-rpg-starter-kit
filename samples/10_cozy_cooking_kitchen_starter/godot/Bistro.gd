extends "res://Art.gd"

const SWEET_MIN := 0.38
const SWEET_MAX := 0.62
const SWEEP_SECONDS := 1.6
const BASE_GOLD := 12
const COMBO_TIP := 4

enum Step { CHOP, SIZZLE, SERVE, SOLD }
const ACTION := Rect2(796, 497, 430, 78)
const RESET := Rect2(796, 592, 430, 65)
const STATIONS := ["Chop", "Pan", "Serve"]
var room := texture("Room")
var chef := texture("Chef")
var smile := texture("Smile")
var board := texture("Board")
var knife := texture("Knife")
var pan := texture("Pan")
var plate := texture("Plate")
var toast := texture("Toast")
var coin := texture("Coin")
var step := Step.CHOP
var chops := 0
var combo := 0
var gold := 0
var payout := 0
var clock := 0.0
var sweep := 0.0
var miss := 0.0
var pop := 0.0
var cut := 0.0

func needle() -> float:
	return pingpong(sweep / SWEEP_SECONDS, 1)

func sweet() -> bool:
	return needle() >= SWEET_MIN and needle() <= SWEET_MAX

func next_order() -> void:
	step = Step.CHOP
	chops = 0
	payout = 0
	miss = 0
	sweep = 0
	pop = 0
	cut = 0

func advance() -> void:
	match step:
		Step.CHOP:
			cut = 0.23
			chops += 1
			if chops == 3: step = Step.SIZZLE
		Step.SIZZLE:
			if sweet():
				step = Step.SERVE
			else:
				combo = 0
				miss = 0.85
		Step.SERVE:
			combo = mini(combo + 1, 3)
			payout = BASE_GOLD + (combo - 1) * COMBO_TIP
			gold += payout
			pop = 1.8
			step = Step.SOLD
		Step.SOLD:
			next_order()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE: advance()
		elif event.keycode == KEY_R: reset()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if ACTION.has_point(event.position): advance()
		elif RESET.has_point(event.position): reset()

func reset() -> void:
	gold = 0
	combo = 0
	next_order()

func _process(delta: float) -> void:
	clock += delta
	miss = maxf(0, miss - delta)
	cut = maxf(0, cut - delta)
	pop = maxf(0, pop - delta)
	if step == Step.SIZZLE:
		sweep += delta
	queue_redraw()

func hint() -> String:
	match step:
		Step.CHOP: return "Chop the loaf three times"
		Step.SIZZLE: return "Miss! Try green again" if miss > 0 and not sweet() else "Tap Sizzle inside green"
		Step.SERVE: return "Golden! Serve the toast"
		_: return "Honey Toast    +%d Gold" % payout

func action_label() -> String:
	match step:
		Step.CHOP: return "Chop    %d / 3" % chops
		Step.SIZZLE: return "Sizzle"
		Step.SERVE: return "Serve Honey Toast"
		_: return "Next order"

func _draw() -> void:
	sprite(room, 0, 0)
	var sold := step == Step.SOLD
	var cooking := step == Step.SIZZLE
	sprite(smile if step >= Step.SERVE else chef, 160, 14 + 5 * sin(clock * 3))
	if step == Step.CHOP:
		sprite(board, 132, 410)
		sprite(knife, 210 + 90 * chops, 354 + 70 * sin(cut * 13.65))
	else:
		if cooking: sprite(pan, 124, 404)
		else: sprite(plate, 132, 410)
		sprite(toast, 214, 359 + (8 * sin(clock * 12) if cooking else 0.0))
		for i in 12:
			var t := fmod(i * 0.32 + clock * 0.94, 1)
			var x := 376 + (-1 if i % 2 == 0 else 1) * (139 + (i * 27 % 86)) + 10 * sin(8 * t)
			var y := 520 - 164 * t
			box(x, y, 8, 18, CREAM)
			box(x - 5, y + 5, 18, 7, GOLD)
	if pop > 0:
		var y := 410 - (1.8 - pop) * 62
		panel(Rect2(454, y, 285, 72), PLUM, GOLD)
		sprite(coin, 474, y + 15, 2)
		text(616, y + 36, "+%d Gold" % payout, 34, GOLD)
	panel(Rect2(766, 28, 490, 658), PLUM, GOLD)
	text(1011, 67, "10    /    COZY BISTRO", 22, GOLD)
	text(1011, 119, "Honey Toast", 48, CREAM)
	box(800, 163, 422, 4, LINE)
	sprite(coin, 807, 184, 2)
	text(925, 204, "%d G" % gold, 32, GOLD)
	text(1124, 204, "Combo  x%d" % combo, 28, MINT)
	for i in 3:
		var face := MINT if i < step else (GOLD if i == step else LINE)
		panel(Rect2(794 + i * 146, 260, 142, 66), face, face)
		text(865 + i * 146, 293, STATIONS[i], 25, INK if i <= step else SOFT)
	text(1011, 369, hint(), 28, GOLD if sold else CREAM)
	box(794, 405, 434, 52, INK)
	if cooking:
		box(800, 411, 422, 40, ROSE)
		box(800 + 422 * SWEET_MIN, 411, 422 * (SWEET_MAX - SWEET_MIN), 40, MINT)
		box(791 + 422 * needle(), 395, 18, 72, INK)
		box(795 + 422 * needle(), 399, 10, 64, CREAM)
	else:
		for i in chops: box(800 + i * 142, 411, 138, 40, GOLD if sold else MINT)
	button(ACTION, action_label(), GOLD if cooking and not sweet() else MINT)
	button(RESET, "Reset", CREAM)
