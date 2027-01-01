extends "res://Art.gd"

const BPM := 108
const PERFECT_MS := 45
const GOOD_MS := 95
const FEVER_STEP := 4
const BEAT_MS := 60000.0 / BPM
const CHART := [
	0,1,2,3, 2,1,0,2, 1,3,0,2,
	3,2,1,0, 1,2,0,3, 2,1,2,3
]
const KEYS := [KEY_D, KEY_F, KEY_J, KEY_K]
const COLORS := [MINT, GOLD, ROSE, BLUE]
const PLAY := Rect2(40, 608, 505, 67)
const SLIDER := Rect2(665, 631, 540, 47)
const LINE_Y := 465

var stage := texture("Stage")
var face := texture("Face")
var smile := texture("Smile")
var coat := texture("Coat")
var tail := texture("Tail")
var lute := texture("Lute")
var cap := texture("Cap")
var paw := texture("Paw")
var note := texture("Note")
var clock := 0.0
var elapsed := 0.0
var running := false
var finished := false
var sliding := false
var offset := 0
var index := 0
var combo := 0
var best := 0
var score := 0
var perfect := 0
var good := 0
var miss := 0
var result := ""
var flash := 0.0
var struck := -1

func center(i: int) -> float:
	return 741 + 130 * i

func due(i: int) -> float:
	return (i + 4) * BEAT_MS

func fever() -> int:
	return mini(4, 1 + floori(float(combo) / FEVER_STEP))

func accuracy() -> int:
	return floori((perfect * 100.0 + good * 60.0) / CHART.size())

func rank() -> String:
	if accuracy() >= 95: return "S"
	if accuracy() >= 85: return "A"
	if accuracy() >= 70: return "B"
	return "C"

func start_round() -> void:
	elapsed = 0
	index = 0
	score = 0
	perfect = 0
	good = 0
	miss = 0
	combo = 0
	best = 0
	result = ""
	flash = 0
	running = true
	finished = false
	sliding = false

func judge(lane: int, error_ms: int) -> void:
	struck = CHART[index]
	flash = 0.38
	if lane != struck or error_ms > GOOD_MS:
		result = "Miss"
		miss += 1
		combo = 0
	else:
		combo += 1
		best = maxi(combo, best)
		if error_ms <= PERFECT_MS:
			result = "Perfect"
			perfect += 1
			score += 100 * fever()
		else:
			result = "Good"
			good += 1
			score += 60 * fever()
	index += 1
	if index == CHART.size():
		finished = true
		running = false

# A slow frame can cross several deadlines. Positive offset forgives a late press.
func resolve(lane: int) -> void:
	while running:
		var error_ms := roundi(elapsed - offset - due(index))
		if error_ms > GOOD_MS:
			judge(-1, error_ms)
			continue
		if lane >= 0 and error_ms >= -GOOD_MS: judge(lane, absi(error_ms))
		break

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT: sliding = false

func _input(event: InputEvent) -> void:
	var key := KEY_NONE
	var point := Vector2(-1, -1)
	if event is InputEventKey and event.pressed and not event.echo:
		key = event.keycode
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		point = event.position
		sliding = not running and event.pressed and SLIDER.has_point(point)
		if not event.pressed: return
	elif event is InputEventMouseMotion and sliding:
		point = event.position
	else: return
	if key == KEY_R or PLAY.has_point(point) or (not running and key == KEY_SPACE):
		start_round()
		return
	if not running:
		if sliding: offset = clampi(roundi((point.x - 935) * 0.6), -150, 150)
		if key == KEY_LEFT: offset = maxi(-150, offset - 1)
		if key == KEY_RIGHT: offset = mini(150, offset + 1)
		return
	for i in 4:
		if key == KEYS[i] or Rect2(center(i)-64, 115, 128, 448).has_point(point):
			resolve(i)
			break

func _process(delta: float) -> void:
	clock += delta * 1000
	flash = maxf(0, flash - delta)
	if running:
		elapsed += delta * 1000
		resolve(-1)
	queue_redraw()

func _draw() -> void:
	sprite(stage, 0, 0)
	var beat := (elapsed if running else clock) / BEAT_MS
	draw_bard(beat)
	panel(Rect2(32, 25, 521, 88), PLUM, GOLD)
	text(293, 69, "12    /    BEAT CLOCK     %d BPM" % BPM, 27, CREAM)
	button(PLAY, "Restart   [R]" if running else ("Play again   [Space]" if finished else "Start   [Space]"), GOLD)
	panel(Rect2(604, 25, 646, 660), PLUM, GOLD)
	text(745, 71, "%05d pts" % score, 29, CREAM)
	text(942, 71, "Combo %d" % combo, 25, MINT)
	text(1122, 71, "Fever x%d" % fever(), 27, GOLD)
	box(652, 103, 546, 6, INK)
	box(652, 103, 546.0 * index / CHART.size(), 6, GOLD)
	if not finished:
		draw_track(beat)
	else:
		text(927, 195, "Rank  " + rank(), 79, GOLD)
		text(927, 290, "%d%%    /    Best combo %d" % [accuracy(), best], 33, CREAM)
		for i in 3:
			text(926, 362 + 61 * i, ["Perfect   ", "Good   ", "Miss   "][i] + str([perfect, good, miss][i]), 32, [MINT, GOLD, ROSE][i])
	text(935, 599, "Offset   " + ("+" if offset > 0 else "") + str(offset) + " ms    /    " + ("Locked" if running else "Drag or use arrows"), 23, SOFT if running else CREAM)
	box(685, 649, 500, 9, INK)
	box(933, 640, 4, 27, SOFT)
	box(925 + offset / 0.6, 636, 20, 34, SOFT if running else MINT)

func draw_track(beat: float) -> void:
	for i in 4:
		var x := center(i)
		box(x - 62, 123, 124, 388, INK)
		var lit := flash > 0 and struck == i
		panel(Rect2(x - 63, 504, 126, 60), CREAM if lit else COLORS[i], COLORS[i])
		text(x, 534, "DFJK"[i], 31, INK)
	box(654, LINE_Y - 3, 544, 6, GOLD)
	if fmod(beat, 1) < 0.15: box(654, LINE_Y - 6, 544, 12, CREAM)
	for j in range(index, CHART.size()):
		var y := LINE_Y - (due(j) - elapsed) / BEAT_MS * 80
		if y < 139: break
		var lane: int = CHART[j]
		panel(Rect2(center(lane)-55, y-16, 110, 32), COLORS[lane], CREAM)
	var cue := ""
	var color := CREAM
	if not running: cue = "Tap D F J K on the line"
	elif result != "":
		cue = result
		color = MINT if result == "Perfect" else (GOLD if result == "Good" else ROSE)
	elif elapsed < due(0): cue = "Ready   " + str(ceili(4 - elapsed/BEAT_MS))
	if cue.is_empty(): return
	panel(Rect2(47, 516, 490, 70), PLUM, GOLD)
	text(292, 550, cue, 38 if running else 32, color)

func draw_bard(beat: float) -> void:
	var phase := beat * PI
	var x := 292 + 23 * sin(phase)
	var y := 180 - absf(sin(phase)) * 25
	sprite(tail, x - 219 + 14 * sin(phase * 2), y + 129, 4)
	sprite(coat, x - 164, y + 215)
	sprite(smile if (flash > 0 and result != "Miss") or fmod(beat, 4) < 0.22 else face, x - 168, y, 3.5)
	sprite(cap, x - 138, y - 33, 3.5)
	sprite(lute, x - 125, y + 221, 3.6)
	sprite(paw, x - 114, y + 271 + sin(phase * 2) * 19, 3)
	sprite(paw, x + 80, y + 266, 2.65)
	for i in 2:
		sprite(note, 54 + 416 * i, 338 - fmod(beat + i, 2) * 86, 3)
