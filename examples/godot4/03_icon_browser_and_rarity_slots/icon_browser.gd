extends "res://examples/godot4/workbench.gd"
## Paginated inspection keeps at most 32 grid slots resident even for 600 IDs.
var atlas := SmallHoursIconAtlas.new()
var selected := "lantern"
var _grid := Control.new()
var _details := Control.new()
var _paper := false
var _page := 0
var _query := ""
var _count: Label
var _backdrop: Button
var _previous: Button
var _next: Button
var _empty: Label

## Search and paging share a redraw path so filtering can never strand an empty page.
func _ready() -> void:
	heading("Icon library","Inspect painted icons, compare slot states and preview atlas cuts.")
	var input := LineEdit.new()
	place(self,input,1260,157,590,64)
	input.mouse_filter = MOUSE_FILTER_STOP
	input.name = "Search"
	input.placeholder_text = "Search icons by name…"
	input.add_theme_font_override("font",BODY)
	input.add_theme_font_size_override("font_size",26)
	var skin := surface("102120","9f8a61")
	skin.content_margin_left = 22
	input.add_theme_stylebox_override("normal",skin)
	input.text_changed.connect(_search)
	place(self,_grid,70,264,1114,756)
	place(self,_details,1210,264,640,756)
	_count = caption(self,"",107,286,466,GOLD,23)
	_backdrop = chip(self,"",823,279,326,_toggle)
	_previous = chip(self,"Previous",109,935,164,_turn.bind(-1))
	_next = chip(self,"Next",980,935,164,_turn.bind(1))
	_empty = words(self,"",288,936,680,54,22,MUTED,UI,true)
	_draw_grid()

## Reset pagination on each text change. Spaces may stand for underscores.
func _search(value: String) -> void:
	_query = value
	_page = 0
	_draw_grid()

## Outer navigation buttons disable at the first and last page.
func _turn(delta: int) -> void:
	_page += delta
	_draw_grid()

## Change just the viewing surface to check contrast.
func _toggle() -> void:
	_paper = not _paper
	_draw_grid()

## Capture the ID, never a grid index that could change after filtering.
func _choose(id: String) -> void:
	selected = id
	_draw_grid()

## Build just the visible page. Tooltips preserve full names when labels truncate.
func _draw_grid() -> void:
	clear_children(_grid)
	var ids := atlas.search_icons(_query)
	var pages := maxi(1,ceili(ids.size()/32.0))
	_previous.disabled = _page == 0
	_next.disabled = _page+1 >= pages
	_count.text = "%d ICONS    /    PAGE %d OF %d" % [ids.size(),_page+1,pages]
	_backdrop.text = "Backdrop  ·  Warm Parchment" if _paper else "Backdrop  ·  Dark Walnut"
	_empty.text = "Choose an icon to inspect its frames" if ids.size() else "No matches. Clear the search to see the full set."
	if not selected in ids and ids.size():
		selected = ids[0]
	card(_grid,0,0,1114,756,"281e1a","8d6545")
	if _paper:
		box(_grid,"parchment_window",9,80,1096,576)
	else:
		rule(_grid,40,80,1034,"72513e")
		rule(_grid,40,655,1034,"72513e")
	for i in mini(32,ids.size()-_page*32):
		var id := ids[_page*32+i]
		var x := 33 + (i%8)*131
		var y := 106 + floori(i/8.0)*136
		var target := hit(_grid,x,y,130,125,_choose.bind(id))
		target.tooltip_text = id
		var slot := atlas.build_rarity_slot(id,"selected" if id == selected else "normal")
		place(target,slot,21,0,88,88)
		var label := words(target,id.capitalize(),0,89,130,34,18,INK if _paper else (GOLD if selected == id else CREAM),UI,true)
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_inspect()

## Preview a real texture in each slot type, then cut the portrait into nine cells.
func _inspect() -> void:
	clear_children(_details)
	var p := card(_details,0,0,640,756)
	caption(p,"SELECTED ICON",38,30,400,JADE,19)
	var title := words(p,selected.capitalize(),36,68,430,72,48,CREAM,TITLE)
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	caption(p,selected + "  ·  64 px slot",39,146,460)
	var large := pic(p,"",451,27,148,148)
	large.texture = atlas.get_icon(selected,128)
	rule(p,38,207,564,EDGE)
	caption(p,"SLOT STATES",38,228,450,JADE,19)
	var states := ["normal","hover","selected","gold","arcane"]
	for i in states.size():
		var slot := atlas.build_rarity_slot(selected,states[i])
		place(p,slot,40+118*i,285,88,88)
		words(p,states[i].capitalize(),26+118*i,378,116,35,20,CREAM,UI,true)
	rule(p,38,443,564,EDGE)
	caption(p,"PORTRAIT",38,467,210,JADE,19)
	caption(p,"3 × 3 ATLAS",348,467,254,JADE,19)
	var face := texture("art/rowan")
	var portrait_view := SmallHoursSpriteAdapter.frame_portrait(face,texture("portrait_frame"))
	place(p,portrait_view,37,513,211,211)
	var slices := SmallHoursSpriteAdapter.slice_grid(face,Vector2i(128,128))
	for i in slices.size():
		var cell := pic(p,"",352+(i%3)*72,515+floori(i/3.0)*72,66,66)
		cell.texture = slices[i]
