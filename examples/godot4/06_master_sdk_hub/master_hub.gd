extends "res://examples/godot4/workbench.gd"
## F5 entry point. Mount one exhibit at a time to release unused 3D resources.
const SCENES := [
	preload("res://examples/godot4/01_cozy_rpg_hud_and_inventory/tavern.tscn"),
	preload("res://examples/godot4/02_nine_slice_theme_builder/theme_builder.tscn"),
	preload("res://examples/godot4/03_icon_browser_and_rarity_slots/icon_browser.tscn"),
	preload("res://examples/godot4/04_3d_character_and_boss_stage/stage.tscn"),
	preload("res://examples/godot4/05_3d_interactive_trap_vault/vault.tscn")]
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
	caption(self,"ASSET  SDK    /    2.0.0",135,59,270,MUTED,17)
	var names := ["Tavern","UI themes","Icon library","3D stage","Trap vault"]
	for i in names.size():
		var tab := chip(self,names[i],427+224*i,26,208,launch.bind(i))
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
	place(p,scroll,50,135,945,420)
	scroll.mouse_filter = MOUSE_FILTER_STOP
	var list := VBoxContainer.new()
	scroll.add_child(list)
	for pack in packs:
		var row := Control.new()
		row.custom_minimum_size = Vector2(900,76)
		list.add_child(row)
		caption(row,pack.title,0,0,888,CREAM,23).text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		caption(row,"%s    /    %s    /    Assets   %d" % [pack.kind,pack.version,pack.asset_count],0,35,880)
	rule(p,49,564,940,EDGE)
	caption(p,"SDK MODULES",49,593,900,JADE)
	var loaded := PackedStringArray()
	for entry in ProjectSettings.get_global_class_list():
		if entry.path.begins_with("res://sdk/godot4/") and ResourceLoader.exists(entry.path):
			loaded.append(entry["class"].trim_prefix("SmallHours"))
	# Break the list before measuring the label to avoid an oversized minimum width.
	for i in range(0,loaded.size(),3):
		caption(p,"Available    ·    " + "    /    ".join(loaded.slice(i,i+3)),49,638+int(i/3.0)*36,914,CREAM,21)
	caption(p,"ADD A PACK",49,766,900,JADE)
	words(p,"Extract under res://packs/<folder>/ and let Godot import.\nUse icons_128x128/ for icons or include pack.json for custom paths.\nRelaunch a tab to refresh its catalog.",49,808,934,119,23,CREAM,BODY)
