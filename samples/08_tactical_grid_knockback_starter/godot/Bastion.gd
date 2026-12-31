extends "res://Art.gd"

const START := Vector2i(1, 3)
const TARGET := Vector2i(3, 2)
const ROCKS := [Vector2i(1, 2), Vector2i(2, 0), Vector2i(4, 4)]
const SUGGESTED := Vector2i(2, 2)
const STEPS := 4
const DIRECTIONS := [Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN]
const ORIGIN := Vector2(136, 80)
const CELL := 112
const BASH := Rect2(786, 428, 360, 72)
const UNDO := Rect2(786, 520, 360, 68)
var ruins := texture("Ruins")
var knight := texture("Knight")
var imp := texture("Imp")
var stone := texture("Stone")
var buckler := texture("Buckler")
var hero := START
var enemy := TARGET
var hp := 12
var routes := {}
var hover := Vector2i(-1, -1)
var impact := 0.0

func _ready() -> void:
	for x in 5:
		for y in 5:
			var cell := Vector2i(x, y)
			var route := path_to(cell)
			if not route.is_empty() and route.size() <= STEPS:
				routes[cell] = route

func free_tile(cell: Vector2i) -> bool:
	return Rect2i(0, 0, 5, 5).has_point(cell) and cell != enemy and cell not in ROCKS

func distance(a: Vector2i, b: Vector2i) -> int:
	var d := (a - b).abs()
	return d.x + d.y

# A* with unit edges. Return the cells stepped onto, excluding the starting cell.
func path_to(goal: Vector2i) -> Array[Vector2i]:
	var frontier: Array[Vector2i] = [START]
	var cost := {START: 0}
	var parent := {}
	var path: Array[Vector2i] = []
	while not frontier.is_empty():
		var best := frontier[0]
		for cell in frontier:
			if cost[cell] + distance(cell, goal) < cost[best] + distance(best, goal):
				best = cell
		frontier.erase(best)
		if best == goal:
			while best != START:
				path.push_front(best)
				best = parent[best]
			break
		for direction: Vector2i in DIRECTIONS:
			var next := best + direction
			var steps: int = cost[best] + 1
			if free_tile(next) and steps < cost.get(next, 999):
				cost[next] = steps
				parent[next] = best
				if next not in frontier:
					frontier.append(next)
	return path

func can_bash(from: Vector2i) -> bool:
	return hp == 12 and distance(from, enemy) == 1 and free_tile(2 * enemy - from)

func _input(event: InputEvent) -> void:
	var undo := false
	var bash := false
	if event is InputEventMouse:
		hover = Vector2i(((event.position - ORIGIN) / CELL).floor())
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		undo = UNDO.has_point(event.position)
		bash = BASH.has_point(event.position) or (hero != START and hover == enemy)
		if hero == START and routes.has(hover):
			hero = hover
	if event is InputEventKey and event.pressed and not event.echo:
		undo = event.keycode == KEY_U or event.keycode == KEY_R
		bash = event.keycode == KEY_SPACE
	if undo:
		hero = START
		enemy = TARGET
		hp = 12
		impact = 0
	elif bash and hero == START and routes.has(SUGGESTED):
		hero = SUGGESTED
	elif bash and can_bash(hero):
		enemy += enemy - hero
		hp -= 6
		impact = 0.32
	queue_redraw()

func _process(delta: float) -> void:
	if impact > 0:
		impact = maxf(0, impact - delta)
		queue_redraw()

func at(cell: Vector2i) -> Vector2:
	return ORIGIN + Vector2(cell) * CELL

func tile(cell: Vector2i, fill: Color, edge: Color) -> void:
	var area := Rect2(at(cell) + Vector2(4, 0), Vector2(104, 104))
	draw_rect(area, fill)
	draw_rect(area.grow(-3), edge, false, 6)

func _draw() -> void:
	sprite(ruins, 0, 0)
	var moved := hero != START
	var done := hp < 12
	var focus := hero if moved else (hover if routes.has(hover) else SUGGESTED)
	var aimed := can_bash(focus)
	var ready := moved and aimed
	for cell: Vector2i in ROCKS:
		var pos := at(cell)
		sprite(stone, pos.x, pos.y)
	if not moved:
		for cell: Vector2i in routes:
			tile(cell, Color("2464bfd9"), BLUE)
		tile(focus, Color("328acb"), CREAM)
		for step: Vector2i in routes[focus]:
			var dot := at(step) + Vector2(56, 52)
			box(dot.x - 8, dot.y - 8, 16, 16, CREAM)
	tile(hero, Color("22488e"), BLUE)
	tile(enemy, Color("a44251"), ROSE)
	if aimed:
		var direction := enemy - focus
		var landing := enemy + direction
		tile(landing, Color("702f42c9"), GOLD)
		var tip := at(landing) + Vector2(52, 48)
		var axis := Vector2(direction) * 4
		var side := Vector2(-axis.y, axis.x)
		for i in range(-13, 5):
			var pt := tip + axis * i
			box(pt.x, pt.y, 10, 10, GOLD)
		for i in 7:
			for signum in [-1, 1]:
				var pt: Vector2 = tip + axis * (5 - i) + side * i * signum
				box(pt.x, pt.y, 10, 10, GOLD)
	var unit := at(hero)
	sprite(knight, unit.x, unit.y - 6)
	var foe := at(enemy).lerp(at(TARGET), pow(impact / 0.32, 2))
	sprite(imp, foe.x, foe.y - 6 - 28 * sin(impact / 0.32 * PI))
	box(foe.x + 12, foe.y - 5, 88, 14, INK)
	box(foe.x + 16, foe.y - 1, 80 * hp / 12.0, 6, ROSE)

	panel(Rect2(748, 64, 436, 588), PLUM, GOLD)
	sprite(buckler, 766, 78)
	text(1016, 134, "Shield Bash", 39, CREAM)
	box(786, 192, 360, 4, LINE)
	text(966, 237, "Ember Imp     /     %d HP" % hp, 27, CREAM)
	box(790, 272, 352, 20, INK)
	box(794, 276, 344 * hp / 12.0, 12, ROSE)
	text(966, 340, "-6 HP   /   BUMP +1", 31, GOLD if aimed or done else SOFT)
	var hint := "Move beside the imp"
	if done:
		hint = "Hit!   /   Pushed one tile"
	elif ready:
		hint = "Gold arrow marks landing"
	elif moved:
		hint = "Undo to move closer"
	else:
		hint = "Blue tiles   /   %d of %d steps" % [routes[focus].size(), STEPS]
	text(966, 389, hint, 22, MINT if done else BLUE)
	button(BASH, "Bash landed" if done else ("Bash now" if moved else "Move to marker"), GOLD, not moved or ready)
	button(UNDO, "Undo Move", MINT, moved)
	text(966, 618, "Space   Bash      /      U   Undo" if moved else "Or pick a blue tile beside the imp", 20, SOFT)
