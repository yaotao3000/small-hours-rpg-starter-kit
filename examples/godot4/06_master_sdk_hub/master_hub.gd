extends "res://examples/godot4/workbench.gd"
## F5 entry point. Mount one exhibit at a time to release unused 3D resources.
const SCENES := [
	preload("res://examples/godot4/01_cozy_rpg_hud_and_inventory/tavern.tscn"),
	preload("res://examples/godot4/02_nine_slice_theme_builder/theme_builder.tscn"),
	preload("res://examples/godot4/03_icon_browser_and_rarity_slots/icon_browser.tscn"),
	preload("res://examples/godot4/04_3d_character_and_boss_stage/stage.tscn"),
	preload("res://examples/godot4/05_3d_interactive_trap_vault/vault.tscn"),
	preload("res://examples/godot4/07_3d_dual_season_modular_showcase/showcase.tscn")]
const STOREFRONTS := {
	"360° Catalog ↗": "https://small-hours-assets.vercel.app/",
	"itch.io Packs ↗": "https://yaotao3000.itch.io/",
	"Fab 3D ↗": "https://www.fab.com/sellers/Small%20Hours",
	"CGTrader ↗": "https://www.cgtrader.com/designers/jamesyao64",
}
# A dropped manifest may select a known destination, never an arbitrary shell target.
const PACK_LINKS := {
	"https://yaotao3000.itch.io/animated-dungeon-traps-relics-v3": "8 props ↗",
	"https://yaotao3000.itch.io/small-hours-14-hero-3d-craft-collection-v2": "More 3D ↗",
	"https://yaotao3000.itch.io/animated-stylized-rpg-heroes-bosses-v2": "4 heroes ↗",
	"https://www.fab.com/listings/2cbcff29-e66c-4617-a485-0e88a83f8d38": "Free v2 on Fab ↗",
	"https://yaotao3000.itch.io/lantern-parchment-fantasy-rpg-ui": "Complete UI ↗",
	"https://small-hours-assets.vercel.app/free": "Free library ↗",
}
const ROW_HEIGHT := 76
const ROW_GAP := 4
var open_url: Callable = _open_in_browser
var exhibit: Control
var drawer := Control.new()
var _host := Control.new()
var _tabs: Array[Button] = []

## Create persistent navigation above the interchangeable scene.
func _ready() -> void:
	place(self,_host,0,0,1920,1080)
	card(self,-10,-14,1940,122,"0c1b1d","8a6941")
	icon(self,"lantern",51,17,72)
	words(self,"Small Hours",132,10,282,56,42,GOLD,TITLE)
	caption(self,"ASSET  SDK    /    2.3.0",135,59,270,MUTED,17)
	var names := ["Tavern","UI themes","Icon library","3D stage","Trap vault","07 · Fjordhold 3D"]
	# Keep the existing launch indices stable. Group the new tab with the 3D tools.
	var positions := [370,568,766,1162,1360,964]
	for i in names.size():
		var tab := chip(self,names[i],positions[i],26,188,launch.bind(i))
		_tabs.append(tab)
	chip(self,"Pack diagnostics",1582,26,267,_diagnostics,true)
	place(self,drawer,0,108,1920,972)
	drawer.visible = false
	launch(2)

## Replace the visible exhibit by zero-based index. Scene state resets on each visit.
func launch(index: int) -> void:
	drawer.hide()
	clear_children(_host)
	exhibit = SCENES[index].instantiate()
	_host.add_child(exhibit)
	for i in _tabs.size():
		var active := i == index
		_tabs[i].add_theme_stylebox_override("normal",surface("294b41" if active else "0c1b1d",JADE if active else "0c1b1d",9))
		_tabs[i].add_theme_color_override("font_color",Color(JADE if active else CREAM))

## Only a user action in a graphical session can leave the hub.
func _open_in_browser(url: String) -> void:
	if DisplayServer.get_name() != "headless":
		OS.shell_open(url)

## Offer one relevant action per row, falling back to a known preview if present.
func _pack_url(pack: Dictionary) -> String:
	for field in ["store_url","preview_url"]:
		var url: Variant = pack.get(field)
		if url is String and PACK_LINKS.has(url):
			return url
	return ""

## Rescan on open and keep long pack lists scrollable, including newly imported folders.
func _diagnostics() -> void:
	drawer.visible = not drawer.visible
	if not drawer.visible:
		return
	clear_children(drawer)
	var cover := hit(drawer,0,0,1920,972,_diagnostics)
	cover.add_theme_stylebox_override("normal",surface("061112b0","061112b0",0))
	var p := card(drawer,877,0,1043,972,PANEL,"987848")
	p.mouse_filter = MOUSE_FILTER_STOP
	var packs := SmallHoursPackRegistry.discover_all()
	words(p,"Detected packs   ·   %d" % packs.size(),49,29,750,80,47,GOLD,TITLE)
	chip(p,"Close",815,39,175,_diagnostics)
	var scroll := ScrollContainer.new()
	# Show exactly five rows at either end of a longer catalog.
	place(p,scroll,50,135,945,5*ROW_HEIGHT+4*ROW_GAP)
	scroll.mouse_filter = MOUSE_FILTER_STOP
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",ROW_GAP)
	scroll.add_child(list)
	for pack in packs:
		var row := Control.new()
		row.custom_minimum_size = Vector2(900,ROW_HEIGHT)
		list.add_child(row)
		var url := _pack_url(pack)
		var width := 888 if url.is_empty() else 705
		var title := caption(row,pack.title,0,0,width,CREAM,23)
		var details := caption(row,"%s    /    %s    /    Assets   %d" % [pack.kind,pack.version,pack.asset_count],0,35,width)
		for line in [title,details]:
			line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			line.max_lines_visible = 1
			line.size.x = width
		if not url.is_empty():
			var link := hit(row,720,10,180,48,open_url.bind(url))
			link.text = PACK_LINKS[url]
			link.alignment = HORIZONTAL_ALIGNMENT_RIGHT
			link.add_theme_font_override("font",UI)
			link.add_theme_font_size_override("font_size",20)
			link.add_theme_color_override("font_color",Color(JADE))
	rule(p,49,564,940,EDGE)
	caption(p,"SDK MODULES",49,581,900,JADE)
	var loaded := PackedStringArray()
	for entry in ProjectSettings.get_global_class_list():
		if entry.path.begins_with("res://sdk/godot4/") and ResourceLoader.exists(entry.path):
			loaded.append(entry["class"].trim_prefix("SmallHours"))
	# Break the list before measuring the label to avoid an oversized minimum width.
	for i in range(0,loaded.size(),3):
		caption(p,"Available    ·    " + "    /    ".join(loaded.slice(i,i+3)),49,621+int(i/3.0)*36,914,CREAM,21)
	caption(p,"ADD A PACK",49,748,900,JADE)
	words(p,"Extract under res://packs/<folder>/, let Godot import, then reopen the tab.\nUse icons_128x128/ for icons or include pack.json for custom paths.",49,788,940,68,23,CREAM,BODY)
	var x := 49
	for label in STOREFRONTS:
		chip(p,label,x,880,223,open_url.bind(STOREFRONTS[label]))
		x += 239
