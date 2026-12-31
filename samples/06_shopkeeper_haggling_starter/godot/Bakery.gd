extends "res://Art.gd"

const BUDGET := 112
const TRACK := Rect2(772, 336, 364, 56)
const OFFER := Rect2(764, 460, 380, 76)
var counter := texture("Counter")
var pip := texture("Pip")
var grin := texture("Grin")
var worry := texture("Worry")
var coin := texture("Coin")
var markup := 0
var price: int:
	get: return 100 + markup
var gold := 0
var dragging := false
var refused := false
var pop := 0.0

func adjust(value: int) -> void:
	markup = clampi(value, -10, 25)
	refused = false

func _input(event: InputEvent) -> void:
	var submit := false
	var reset := false
	if event is InputEventKey and event.pressed and not event.echo:
		reset = event.keycode == KEY_R
		submit = event.keycode == KEY_SPACE
		if gold == 0 and event.keycode == KEY_LEFT:
			adjust(markup - 1)
		if gold == 0 and event.keycode == KEY_RIGHT:
			adjust(markup + 1)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed and gold == 0 and TRACK.grow_individual(16, 0, 16, 0).has_point(event.position)
		submit = event.pressed and OFFER.has_point(event.position)
	if event is InputEventMouseMotion and not (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		dragging = false
	if dragging and event is InputEventMouse:
		adjust(roundi((event.position.x - TRACK.position.x) * 35 / TRACK.size.x) - 10)
	if reset or (gold > 0 and submit):
		gold = 0
		pop = 0
		dragging = false
		adjust(0)
	elif submit:
		refused = price > BUDGET
		if not refused:
			gold = price
			pop = 1.6
			dragging = false
	queue_redraw()

func _process(delta: float) -> void:
	if pop > 0:
		pop = maxf(0, pop - delta)
		queue_redraw()

func _draw() -> void:
	sprite(counter, 0, 0)
	var sold := gold > 0
	var high := price > BUDGET
	var accent := ROSE if high else MINT
	var speech := "One honey loaf, please!"
	if sold:
		speech = "A deal! Thanks, baker!"
	elif refused:
		speech = "I only have %d G..." % BUDGET
	elif high:
		speech = "That's a bit steep..."
	elif markup < 0:
		speech = "What a bargain!"
	elif markup > 5:
		speech = "I can stretch to that."
	var hop := maxf(0, pop - 1) * sin(pop * 21) * 25
	sprite(grin if sold or markup < 0 else (worry if high else pip), 172, 156 - absf(hop))
	panel(Rect2(136, 40, 464, 88), CREAM, GOLD)
	box(338, 124, 28, 12, INK)
	box(342, 120, 20, 12, CREAM)
	box(346, 130, 12, 10, INK)
	text(368, 84, speech, 30, INK)

	panel(Rect2(716, 72, 476, 576), PLUM, GOLD)
	text(954, 132, "Honey loaf", 44, CREAM)
	text(954, 187, "BAKERY    /    BASE  100 G", 21, GOLD)
	box(760, 222, 388, 4, LINE)
	sprite(coin, 792, 259, 3)
	text(936, 287, str(price) + " G", 46, CREAM)
	text(1080, 287, ("+" if markup > 0 else "") + str(markup) + "%", 28, accent)
	var knob := TRACK.position.x + (markup + 10) * TRACK.size.x / 35
	box(768, 352, 372, 24, INK)
	box(772, 356, 364, 16, LINE)
	box(772, 356, knob - 772, 16, accent)
	box(872, 348, 8, 32, CREAM)
	panel(Rect2(knob - 16, 340, 32, 44), GOLD, CREAM)
	text(788, 410, "-10%", 23, SOFT)
	text(1114, 410, "+25%", 23, SOFT)
	button(OFFER, "New round" if sold else "Make offer", MINT if sold else GOLD)
	text(954, 588, "Till   /   %d Gold" % gold if sold else "Drag or use arrows    /    Space to offer", 20, MINT if sold else SOFT)
	if pop > 0:
		var y := 186 + pop * 44
		panel(Rect2(460, y, 226, 70), INK, GOLD)
		text(573, y + 35, "+%d Gold" % gold, 32, GOLD)
