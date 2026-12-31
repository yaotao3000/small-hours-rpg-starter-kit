extends "res://Art.gd"

enum Phase { READY, CAST, STRIKE, REEL, CAUGHT, LOST }
const LOW := 0.33
const HIGH := 0.72
const CAST_TIME := 0.55
var lake := texture("Lake")
var bobber := texture("Float")
var trout := texture("Trout")
var phase := Phase.READY
var elapsed := 0.0
var tension := 0.45
var velocity := 0.0
var progress := 0.0
var danger := 0.0
var loss := ""
var mouse_held := false
var space_held := false

func enter(next: Phase) -> void:
	phase = next
	elapsed = 0
	if phase == Phase.CAST:
		tension = 0.45
		velocity = 0
		danger = 0
		progress = 0

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		space_held = false
		mouse_held = false

func _input(event: InputEvent) -> void:
	if event is InputEventKey and not event.echo:
		if event.keycode == KEY_R and event.pressed:
			enter(Phase.READY)
		if event.keycode != KEY_SPACE:
			return
		space_held = event.pressed
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_held = event.pressed
	else:
		return
	if not event.pressed:
		return
	match phase:
		Phase.READY, Phase.CAUGHT, Phase.LOST: enter(Phase.CAST)
		Phase.STRIKE: enter(Phase.REEL)

# Fixed ticks keep the spring stable. The fish tugs against the rod in two rhythms.
func _physics_process(dt: float) -> void:
	elapsed += dt
	match phase:
		Phase.CAST:
			if elapsed >= 1.6:
				enter(Phase.STRIKE)
		Phase.STRIKE:
			if elapsed >= 2.2:
				loss = "Missed the bite"
				enter(Phase.LOST)
		Phase.REEL:
			var target := 0.94 if mouse_held or space_held else 0.10
			target += 0.09 * sin(4 * elapsed) + 0.05 * sin(7 * elapsed)
			velocity += (18 * (target - tension) - 7 * velocity) * dt
			tension = clampf(tension + velocity * dt, 0, 1)
			if tension >= LOW and tension <= HIGH:
				progress = minf(1, progress + dt / 4)
			else:
				progress = maxf(0, progress - dt * 0.06)
			var extreme := tension < 0.2 or tension > 0.84
			danger = maxf(0, danger + dt * (1 if extreme else -2))
			if danger >= 1.1:
				loss = "Line snapped" if tension > HIGH else "Slack line"
				enter(Phase.LOST)
			elif progress >= 1:
				enter(Phase.CAUGHT)
	queue_redraw()

func strand(a: Vector2, b: Vector2, width: int, color: Color) -> void:
	var steps := ceili(a.distance_to(b) / 3)
	for i in steps:
		var pt := a.lerp(b, float(i) / steps)
		box(roundf(pt.x / 4) * 4, roundf(pt.y / 4) * 4, width, width, color)

func _draw() -> void:
	sprite(lake, 0, 0)
	var active := phase == Phase.REEL
	var striking := phase == Phase.STRIKE
	var tip := Vector2(500, 242 + (tension * 112 if active else 0.0))
	var water := Vector2(792, 432 + sin(elapsed * 5) * 6)
	if active:
		water.x += sin(elapsed * 3.5) * 100
	var pos := water
	if phase == Phase.CAST:
		var t := minf(1, elapsed / CAST_TIME)
		pos = (tip + Vector2(0, 54)).lerp(water, t)
		pos.y -= 162 * sin(t * PI)
	elif striking:
		pos.y += 16 + 10 * sin(elapsed * 15)
	elif not active:
		pos = tip + Vector2(0, 80)
	var hilt := Vector2(102, 592)
	strand(hilt, tip, 12, INK)
	strand(hilt, tip, 6, GOLD)
	strand(hilt, hilt.lerp(tip, 0.24), 20, INK)
	strand(hilt, hilt.lerp(tip, 0.24), 12, Color("c96448"))
	panel(Rect2(172, 520, 44, 44), PLUM, GOLD)
	strand(tip + Vector2(6, 6), pos - Vector2(0, 44), 4, CREAM)
	if active or striking or (phase == Phase.CAST and elapsed >= CAST_TIME):
		for i in 3:
			var w := 16 + fmod(elapsed * 68 + 24 * i, 72)
			box(water.x - w, 436 + w * 0.22, w * 0.7, 4, CREAM)
			box(water.x + w * 0.3, 436 + w * 0.22, w * 0.7, 4, CREAM)
	sprite(bobber, pos.x - 32, pos.y - 56)
	if striking:
		panel(Rect2(pos.x - 36, pos.y - 167, 72, 90), ROSE, CREAM)
		text(pos.x, pos.y - 122, "!", 62, INK)
	if phase == Phase.CAUGHT:
		panel(Rect2(394, 99, 492, 492), PLUM, GOLD)
		text(640, 157, "CATCH   /   PETAL LAKE", 23, GOLD)
		sprite(trout, 460, 192)
		text(640, 395, "Sakura Trout", 47, CREAM)
		text(640, 457, "32 cm     /     0.48 kg", 25, MINT)
		button(Rect2(476, 492, 328, 66), "Cast again", GOLD)
	elif active:
		panel(Rect2(284, 496, 712, 192), PLUM, CREAM)
		text(418, 535, "LINE TENSION", 21, GOLD)
		var hint := "Hold & release to stay in green"
		if tension < LOW:
			hint = "Hold to reel in!"
		if tension > HIGH:
			hint = "Release to ease off!"
		text(762, 535, hint, 22, ROSE if danger > 0 else CREAM)
		box(332, 566, 616, 44, INK)
		box(340, 574, 600, 28, ROSE)
		box(340 + 600 * LOW, 574, 600 * (HIGH - LOW), 28, MINT)
		var marker := 340 + 600 * tension
		box(marker - 10, 558, 20, 60, INK)
		box(marker - 6, 562, 12, 52, CREAM)
		text(402, 649, "Catch   %d%%" % int(progress * 100), 21, MINT)
		box(498, 638, 442, 19, INK)
		box(502, 642, 434 * progress, 11, MINT)
	else:
		var cue := "Cast   /   Click or Space"
		if phase == Phase.CAST:
			cue = "Wait for the bite..."
		elif striking:
			cue = "Hook now!   /   Click or Space"
		elif phase == Phase.LOST:
			cue = loss + "   /   Click to recast"
		panel(Rect2(360, 580, 560, 92), PLUM, GOLD if not striking else ROSE)
		text(640, 626, cue, 29, GOLD if striking else CREAM)
