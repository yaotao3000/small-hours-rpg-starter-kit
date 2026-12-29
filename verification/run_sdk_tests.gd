extends SceneTree
## Run after --headless --import with a real GPU. Input events exercise the F5 UI.
## Exit status is nonzero on failed checks. Also inspect the engine log for diagnostics.

var total := 0
var passed := 0
var folder := "user://sdk-check-" + str(Time.get_ticks_usec())
var files := PackedStringArray()
var review_dir := OS.get_environment("SMALL_HOURS_REVIEW_DIR")

## Wait until the root window can dispatch layout and input events.
func _initialize() -> void:
	_run.call_deferred()

## Print stable, machine-readable evidence while continuing independent checks.
func check(ok: bool, label: String) -> void:
	total += 1
	if ok:
		passed += 1
	print("PASS " if ok else "FAIL ",label)

## Keep fixtures outside the checkout so no user pack or save is overwritten.
func fixture(file_name: String, value: Variant) -> String:
	var path := folder.path_join(file_name)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var output := FileAccess.open(path,FileAccess.WRITE)
	output.store_string(JSON.stringify(value))
	output.close()
	files.append(path)
	return path

## Validate v1 compatibility plus mixed, manifest-free downloads and malformed input.
func registry_tests() -> void:
	var packs := SmallHoursPackRegistry.discover_all()
	for id in ["3d_goblin_raider_v3_free","3d_slime_king_v3_free","3d_espresso_v21_free","3d_dungeon_traps_v3_free","ui_lantern_parchment_free"]:
		check(packs.any(func(p: Dictionary) -> bool: return p.id == id and p.asset_count > 0),id)
	check(SmallHoursPackRegistry.discover_models().size() >= 5,"five model records")
	check(SmallHoursPackRegistry.discover_ui_themes()[0].kind == "ui_theme","UI normalization")
	for kind in SmallHoursPackRegistry.FIELDS:
		var manifest := {"id":"test","kind":kind,"title":"Test","version":"1"}
		manifest[SmallHoursPackRegistry.FIELDS[kind]] = "assets"
		check(SmallHoursPackRegistry.validate_manifest(manifest),"valid " + kind)
		manifest[SmallHoursPackRegistry.FIELDS[kind]] = "../escape"
		check(not SmallHoursPackRegistry.validate_manifest(manifest),"reject traversal " + kind)
	check(not SmallHoursPackRegistry.validate_manifest({"kind":"bogus"}),"reject incomplete metadata")
	var model := {"id":"model","title":"Test","version":"1","kind":"model_3d",
		"models":[{"name":"Entry","glb":"relative/entry.glb","scale":1}]}
	check(SmallHoursPackRegistry.validate_manifest(model),"valid relative model path")
	model.models[0].scale = 0
	check(not SmallHoursPackRegistry.validate_manifest(model),"reject zero model scale")
	model.models[0].scale = 1
	model.models[0].triangles = -4
	check(not SmallHoursPackRegistry.validate_manifest(model),"reject negative geometry counts")
	for path in ["icons/01_weapons/test.png","sounds/test.wav","raw/test.glb","raw/actor.png","raw/._ghost.glb","kit/UI_9Slice_Specs_Complete.json"]:
		fixture(path,{})
	var raw := SmallHoursPackRegistry.discover_all(folder)
	check(raw.size()==5,"raw scan splits five kinds")
	for kind in ["model_3d","icon_set","audio_pack","sprites_2d","ui_theme"]:
		check(raw.any(func(p: Dictionary) -> bool: return p.kind == kind),"found loose "+kind)
	check(raw.filter(func(p: Dictionary) -> bool: return p.kind=="model_3d")[0].models.size()==1,"Finder metadata ignored")

## Verify both formats, all margin rows, cache identity and inherited runtime styles.
func theme_tests() -> void:
	var engine := SmallHoursThemeEngine.new()
	var path := "res://packs/ui_lantern_parchment_free/UI_9Slice_Specs.txt"
	check(engine.parse_specs(path,"res://ui_kit")==46,"46 TXT rows")
	for stem in engine.specs.lantern_walnut:
		var box := engine.style(stem)
		check(box != null and box == engine.style(stem),"style + cache "+stem)
	check(engine.style("speaker_nameplate").texture_margin_top==14,"nameplate top")
	var record := {"path":"ui_themes/test/box.png","left":1,"top":2,"right":3,"bottom":4,"width":100,"height":80,"sliced":true}
	var complete := fixture("UI_9Slice_Specs_Complete.json",{"version":1,"sprites":[record]})
	check(engine.parse_specs(complete)==1 and engine.specs.test.box.margins==Vector4i(1,2,3,4),"Complete JSON LTRB")
	var ui := Control.new()
	check(engine.apply_theme_to_tree(ui,"lantern_walnut"),"apply skin")
	for pair in [["PanelContainer","panel"],["Button","normal"],["Button","hover"],["Button","pressed"],["Button","disabled"],["ProgressBar","fill"],["HSlider","slider"],["TabContainer","tab_selected"],["TooltipPanel","panel"]]:
		check(ui.theme.has_stylebox(pair[1],pair[0]),"theme "+str(pair))
	check(ui.theme.get_stylebox("slider","HSlider").get_minimum_size().y==18,"slider has an 18 px rail")
	check(ui.theme.has_icon("checked","CheckBox"),"checkbox art")
	check(not engine.apply_theme_to_tree(ui,"missing") and ui.theme != null,"unknown skin preserves current")
	ui.free()
	if OS.get_cmdline_user_args().has("--complete"):
		engine.refresh()
		for id in ["lantern_walnut","moonlit_arcane","emerald_grove"]:
			check(engine.specs.has(id) and engine.specs[id].size()==97 and engine.style("slot_normal",id)!=null,"buyer skin "+id)
			for stem in engine.specs.get(id,{}):
				check(engine.style(stem,id)!=null,"Complete "+id+"/"+stem)

## Exercise real source images, clipping, sampling, and optional parallax layers.
func art_tests() -> void:
	var atlas := SmallHoursIconAtlas.new()
	var icons := SmallHoursPackRegistry.files_under("res://icons_64x64",["png"])
	check(icons.size()==32,"32 free icon sources")
	for path in icons:
		var id := path.get_file().get_basename()
		check(atlas.get_icon(id,128)!=null,"load "+id)
	check(atlas.search_icons("")==atlas.list_icons() and atlas.list_icons().size()>=32,"empty filter shows all IDs")
	check("gold_coin_pouch" in atlas.search_icons("GOLD coin"),"case and space search")
	check(atlas.get_icon("no-such-id")==null,"unknown icon")
	if OS.get_cmdline_user_args().has("--complete"):
		check(atlas.list_icons().size()==128,"Complete icon count")
	if OS.get_cmdline_user_args().has("--large"):
		check(atlas.list_icons().size()==632,"600 additional logical IDs")
		check(atlas.list_icons("01_weapons").size()==600,"nested category")
		check(atlas.get_icon("test_000",128).get_width()==128,"exact high DPI")
		check(atlas.get_icon("test_000",96).get_width()==128,"prefer downsampling")
		check(atlas.get_icon("test_000",256).get_width()==128,"largest fallback")
		check(atlas.get_icon("test_000").get_width()==64,"native 64")
		check(atlas.get_icon("test_599")!=null,"SVG import")
	for rarity in ["normal","hover","selected","gold","arcane"]:
		var slot := atlas.build_rarity_slot("lantern",rarity)
		check(slot.texture!=null and slot.get_child(0).texture!=null,"frame "+rarity)
		slot.free()
	var face := load("res://art/rowan.png") as Texture2D
	var cells := SmallHoursSpriteAdapter.slice_grid(face,Vector2i(128,128))
	check(cells.size()==9 and cells[8].region.position==Vector2(256,256),"row-major cells")
	check(SmallHoursSpriteAdapter.slice_grid(face,Vector2i.ZERO).is_empty(),"invalid stride")
	var frames := SmallHoursSpriteAdapter.build_sprite_frames(face,Vector2i(128,128),8,"look")
	check(frames.get_frame_count("look")==9 and frames.get_animation_speed("look")==8,"sprite animation")
	var portrait := SmallHoursSpriteAdapter.frame_portrait(face,load("res://ui_kit/portrait_frame.png"))
	check(portrait.get_child_count()==2 and portrait.get_child(0).texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR,"painted portrait")
	var wide := SmallHoursSpriteAdapter.frame_portrait(load("res://art/tavern.png"),load("res://ui_kit/portrait_frame.png"))
	check(wide.get_child(0).texture.get_size()==Vector2(1080,1080),"crop nonsquare art before masking")
	wide.free()
	var layers := SmallHoursSpriteAdapter.setup_parallax_backdrop(portrait,[face,face],true)
	check(layers[0].scroll_scale.x<layers[1].scroll_scale.x and layers[0].get_child(0).texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"pixel parallax")
	portrait.free()

## Round-trip a save through a fresh model, then attempt to load a damaged snapshot.
func gameplay_tests() -> void:
	var bag := SmallHoursInventoryModel.new()
	check(bag.add_item("tea",2,{"hp":10,"mp":12,"xp":2}) and bag.add_item("tea"),"stack effects")
	check(bag.use_item("tea") and bag.hp==72 and bag.mp==60 and bag.xp==2 and bag.counts.tea==2,"consume")
	check(not bag.add_item("tea",1,{"hp":999}) and bag.counts.tea==2,"reject conflicting definition")
	check(bag.change_gold(10) and not bag.change_gold(-11),"reject overdraft")
	for slot in bag.SLOTS:
		check(bag.add_item(slot,1,{"slot":slot,"attack":2,"guard":1,"magic":3}) and bag.equip(slot),"equip "+slot)
	check(bag.stats()=={"attack":12,"guard":6,"magic":18} and not bag.use_item("boots"),"sum and protect gear")
	var events_gear := []
	bag.equipment_changed.connect(func(slot: String,id: String) -> void: events_gear.append([slot,id]))
	check(bag.unequip("ring") and bag.equip("ring") and events_gear==[["ring",""],["ring","ring"]],"equipment signals")
	var path := fixture("slot.json",{})
	check(bag.save_to_file(path)==OK and not FileAccess.file_exists(path+".tmp"),"replace existing save")
	var copy := SmallHoursInventoryModel.new()
	check(copy.load_from_file(path)==OK and copy.stats()==bag.stats() and copy.counts==bag.counts and copy.gold==10 and copy.hp==72,"save round-trip")
	check(copy.load_from_file(fixture("bad.json",{"schema":1}))==ERR_INVALID_DATA and copy.gold==10,"preserve state on corruption")
	var story := SmallHoursDialogueQuest.new(bag)
	var events := []
	story.quest_started.connect(func(id: String) -> void: events.append("start "+id))
	story.quest_updated.connect(func(_id: String,state: String) -> void: events.append(state))
	story.quest_completed.connect(func(id: String) -> void: events.append("end "+id))
	check(not story.load_graph(fixture("broken.json",{"start":"a","nodes":{"a":{"text":"x","choices":[{"label":"missing","next":"b"}]}}})),"reject dangling graph edge")
	check(story.load_graph("res://examples/godot4/01_cozy_rpg_hud_and_inventory/inn.json") and story.start(),"load inn graph")
	check(not story.choose(2) and story.choose(1) and story.current=="rest","locked path and alternative")
	check(story.choose(0) and story.choose(0) and story.flags.has_letter,"accept on return")
	check(story.choose(0) and bag.counts.hp_vial==1 and bag.gold==34,"quest rewards")
	check(events==["start lantern","active","completed","end lantern"],"journal signal order")
	check(not story.choose(0) and bag.gold==34,"no duplicate reward")

## Use silent PCM fixtures to test real player lifetimes without shipping music.
func audio_tests() -> void:
	var audio := SmallHoursAudioDirector.new()
	audio.pool_size = 2
	root.add_child(audio)
	audio.crossfade_to(null)
	audio.play_sfx(null)
	check(not audio.is_processing(),"optional audio")
	for i in 11:
		check(is_equal_approx(SmallHoursAudioDirector.gains(i/10.0).length_squared(),1.0),"constant power "+str(i))
	var silence := AudioStreamWAV.new()
	var samples := PackedByteArray()
	samples.resize(44100)
	silence.data = samples
	audio.crossfade_to(silence,0)
	audio.crossfade_to(silence.duplicate(),0.04)
	audio.crossfade_to(silence,0.04)
	for i in 5:
		audio.play_sfx(silence)
	check(audio.get_child_count()==4 and audio.is_processing(),"bounded SFX and interrupted fade")
	await create_timer(0.25).timeout
	check(not audio.is_processing() and audio._decks[audio._active].stream==silence,"queue settles")
	audio.free()

## Send viewport-space pointer input through normal Control hit testing.
func click(at: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = at
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event,true)
		await process_frame
	await process_frame

## Wait for viewport compositing before reading back the full-resolution canvas.
func capture(file_name: String, publish := false) -> void:
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := ("res://previews" if publish else review_dir).path_join(file_name + ".jpg")
	var result := image.save_jpg(path,0.92)
	check(result==OK and image.get_size()==Vector2i(1920,1080) and FileAccess.open(path,FileAccess.READ).get_length()<800000,"capture "+file_name)

## Exercise hit testing with the browser replaced before the scene enters the tree.
func storefront_tests(hub: Variant, opened: Array[String]) -> void:
	var stores := {
		"360° Catalog ↗":"https://small-hours-assets.vercel.app/",
		"itch.io Packs ↗":"https://yaotao3000.itch.io/",
		"Fab 3D ↗":"https://www.fab.com/sellers/Small%20Hours",
		"CGTrader ↗":"https://www.cgtrader.com/designers/jamesyao64",
	}
	check(opened.is_empty(),"navigation and diagnostics launch nothing")
	var actions := {}
	for button in hub.drawer.find_children("*","Button",true,false):
		if stores.has(button.text):
			check(not actions.has(button.text),"unique action "+button.text)
			actions[button.text] = button
	var last := Rect2()
	for label in stores:
		var chip: Button = actions.get(label)
		check(chip != null and chip.is_visible_in_tree() and not chip.disabled,"visible chip "+label)
		if not chip:
			continue
		var rect := chip.get_global_rect()
		var panel: Control = chip.get_parent()
		var fits := panel.get_global_rect().encloses(rect) and root.get_visible_rect().encloses(rect)
		fits = fits and rect.position.y > 960 and chip.get_minimum_size().x <= rect.size.x
		if last.has_area():
			fits = fits and last.end.x < rect.position.x and last.position.y == rect.position.y
		for line in panel.get_children():
			if line is Label:
				fits = fits and not line.get_global_rect().intersects(rect)
		check(fits,"clear bottom row "+label)
		last = rect
		opened.clear()
		await click(rect.get_center())
		check(opened == [stores[label]],"routed "+label+" "+stores[label])

## Check optional metadata and activate each starter's link in its own row.
func pack_link_tests(hub: Variant, opened: Array[String]) -> void:
	check(hub._pack_url({})=="" and hub._pack_url({"store_url":"file:///tmp","preview_url":42})=="","ignore missing or untrusted destinations")
	var preview := "https://small-hours-assets.vercel.app/free"
	check(hub._pack_url({"preview_url":preview})==preview,"preview without store")
	var scroll: ScrollContainer = hub.drawer.find_children("*","ScrollContainer",true,false)[0]
	var rows := scroll.get_child(0)
	var packs := SmallHoursPackRegistry.discover_all()
	check(rows.get_child_count()==packs.size(),"one diagnostic row per pack")
	if rows.get_child_count() > 5:
		check(rows.get_child(4).get_global_rect().end.y <= scroll.get_global_rect().end.y and
			rows.get_child(5).global_position.y >= scroll.get_global_rect().end.y,"scroll opens on five full rows")
	var expected := {
		"3d_dungeon_traps_v3_free":"8 props ↗", "3d_espresso_v21_free":"More 3D ↗",
		"3d_goblin_raider_v3_free":"4 heroes ↗", "3d_slime_king_v3_free":"Free v2 on Fab ↗",
		"ui_lantern_parchment_free":"Complete UI ↗",
	}
	for i in mini(rows.get_child_count(),packs.size()):
		var pack := packs[i]
		if not expected.has(pack.id):
			continue
		var row: Control = rows.get_child(i)
		var links := row.find_children("*","Button",false,false)
		check(links.size()==1 and links[0].text==expected[pack.id] and pack.get("preview_url")==preview,"pack action "+pack.id)
		if links.is_empty():
			continue
		var link: Button = links[0]
		var clear := row.get_global_rect().encloses(link.get_global_rect())
		for line in row.find_children("*","Label",false,false):
			clear = clear and not line.get_global_rect().intersects(link.get_global_rect())
		check(clear,"clear action "+pack.id)
		if pack.id == "3d_espresso_v21_free":
			check(pack.get("store_url")=="https://yaotao3000.itch.io/small-hours-14-hero-3d-craft-collection-v2","Espresso links to related 3D")
		scroll.ensure_control_visible(link)
		await process_frame
		opened.clear()
		await click(link.get_global_rect().get_center())
		check(opened == [pack.get("store_url")],"routed "+pack.id+" "+pack.get("store_url",""))

## Load the real main scene. Navigate through tab buttons and inspect visible results.
func scenes() -> void:
	var main: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	var hub: Variant = main.instantiate()
	var opened: Array[String] = []
	hub.open_url = func(url: String) -> void: opened.append(url)
	root.add_child(hub)
	await process_frame
	check(hub.name=="MasterHub" and hub.exhibit.name=="IconBrowser","06 → 03 F5")
	check(hub.exhibit._grid.find_children("*","Button",true,false).size()==32,"32 visible grid buttons")
	await capture("sdk-hub-icon-browser",true)
	if OS.get_cmdline_user_args().has("--large"):
		await click(Vector2(1040,960))
		check(hub.exhibit._page==1,"icon pagination")
	await click(Vector2(1450,187))
	for letter in [KEY_A,KEY_X,KEY_E]:
		var input := InputEventKey.new()
		input.keycode = letter
		input.unicode = letter+32
		input.pressed = true
		root.push_input(input,true)
	await process_frame
	check(hub.exhibit.selected=="axe","keyboard search")
	await click(Vector2(976,302))
	check(hub.exhibit._paper,"toggle parchment")
	await click(Vector2(500,52))
	check(hub.exhibit.name=="Tavern","01 tavern")
	var hearth: Variant = hub.exhibit.find_child("LanternInn",true,false)
	await click(Vector2(96+668*0.9,108+615*0.9))
	check(hearth.hp==92 and hearth.counts[4]==2,"drink potion through HUD")
	await click(Vector2(1040,990))
	check(hearth.accepted,"accept Bram quest")
	await click(Vector2(1550,306))
	check(hearth.coins==152,"journal pays reward")
	await capture("tavern")
	await click(Vector2(730,52))
	check(hub.exhibit.name=="ThemeBuilder","02 theme builder")
	var hint := "1/3 themes installed · Drop in Complete UI for Moonlit Arcane & Emerald Grove"
	var labels: Array = hub.exhibit.find_children("*","Label",true,false)
	check(labels.any(func(line: Label) -> bool: return line.visible and line.text==hint) == (hub.exhibit.engine.specs.size()==1),"single-theme hint matches installation")
	await click(Vector2(584,315))
	check(hub.exhibit._key=="walnut_header" and hub.exhibit._table.get_child_count()>=46,"walnut preview and spec table")
	var previous_size: Vector2 = hub.exhibit._preview.size
	await click(Vector2(520,703))
	check(hub.exhibit._preview.size.x < previous_size.x,"resize preview through slider")
	await click(Vector2(799,890))
	check(not hub.exhibit._size_label.visible,"checkbox hides dimensions")
	await capture("workshop")
	if OS.get_cmdline_user_args().has("--complete"):
		for i in 3:
			await click(Vector2(1220+242*i,181))
			check(hub.exhibit._id==hub.exhibit.engine.specs.keys()[i] and hub.exhibit._table.get_child_count()==97,"switch Complete "+hub.exhibit._id)
	await click(Vector2(1200,52))
	check(hub.exhibit.name=="Stage" and hub.exhibit.clips.size()==6,"04 goblin stage")
	await capture("sdk-3d-stage-live",true)
	var pointer := Vector2(580,485)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.position = pointer
	press.pressed = true
	root.push_input(press,true)
	var rotation_before: float = hub.exhibit.stage._pivot.rotation.y
	var drag := InputEventMouseMotion.new()
	drag.position = pointer+Vector2(48,0)
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(48,0)
	root.push_input(drag,true)
	press.pressed = false
	root.push_input(press,true)
	await process_frame
	check(hub.exhibit.stage._pivot.rotation.y!=rotation_before,"orbit in viewport")
	var camera: Camera3D = hub.exhibit.stage._camera
	var before := camera.position.z
	var wheel := InputEventMouseButton.new()
	wheel.position = Vector2(580,485)
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	root.push_input(wheel,true)
	wheel.pressed = false
	root.push_input(wheel,true)
	await process_frame
	check(camera.position.z < before,"scroll zoom in viewport")
	await click(Vector2(1480,957))
	check(is_equal_approx(camera.position.z,before),"reset camera")
	await click(Vector2(1310,886))
	check(hub.exhibit._index==1,"light preset")
	for action in ["attack","idle","move","hit","death","victory"]:
		check(hub.exhibit.stage.play_semantic(action),"semantic "+action)
		await process_frame
	await click(Vector2(1660,888))
	check(not hub.exhibit.stage._originals.is_empty(),"instance wireframe")
	await capture("wireframe")
	await click(Vector2(1660,888))
	check(hub.exhibit.stage._originals.is_empty(),"restore PBR")
	for i in hub.exhibit.models.size():
		if hub.exhibit.models[i].pack_id=="3d_slime_king_v3_free":
			hub.exhibit.select_model(i)
			check(hub.exhibit.clips.size()==5 and hub.exhibit.stage.play_semantic("move"),"slime hop")
			await capture("slime")
	if OS.get_cmdline_user_args().has("--large"):
		var extra := false
		for i in hub.exhibit.models.size():
			if hub.exhibit.models[i].glb.ends_with("HeroPreview.glb"):
				hub.exhibit.select_model(i)
				extra = hub.exhibit.clips.size()==6 and hub.exhibit.stage.play_semantic("attack")
		check(extra,"live unmanifested GLB in stage picker")
	await click(Vector2(1400,52))
	check(hub.exhibit.name=="Vault" and hub.exhibit.triggers.size()==2,"05 vault")
	await click(Vector2(1670,171))
	check(hub.exhibit.triggers[0].state=="open" and hub.exhibit.triggers[1].state=="fired","trigger both")
	await create_timer(0.45).timeout
	await capture("vault")
	var key := InputEventKey.new()
	key.keycode = KEY_T
	key.pressed = true
	root.push_input(key,true)
	await process_frame
	check(hub.exhibit.triggers[0].state=="closed" and hub.exhibit.triggers[1].state=="armed","keyboard rearm")
	var lever := TrapTriggerNode.new()
	hub.exhibit.add_child(lever)
	lever.configure(hub.exhibit._espresso,"lever")
	check(lever.trigger()=="open" and lever.trigger()=="closed","optional animation lever state")
	await click(Vector2(1700,55))
	check(hub.drawer.visible,"diagnostics drawer")
	for label in hub.drawer.find_children("*","Label",true,false):
		if "Available" in label.text:
			check(label.global_position.x+label.size.x<=1920,"module status within canvas")
	await capture("sdk-pack-diagnostics",true)
	await storefront_tests(hub,opened)
	await pack_link_tests(hub,opened)
	await click(Vector2(1760,174))
	check(not hub.drawer.visible,"close diagnostics after links")
	hub.free()
	var legacy: Node = load("res://core/godot4/unified_launcher.tscn").instantiate()
	root.add_child(legacy)
	await process_frame
	check(legacy.get_child_count()>0,"legacy launcher")
	legacy.free()

## Run the complete GPU suite and clean only the uniquely named scratch files.
func _run() -> void:
	if review_dir.is_empty():
		review_dir = OS.get_user_data_dir().path_join("sdk-review")
	DirAccess.make_dir_recursive_absolute(review_dir)
	print("Capture directory ",review_dir)
	check(RenderingServer.get_current_rendering_method()=="forward_plus" and RenderingServer.get_current_rendering_driver_name()=="metal","Metal Forward+")
	registry_tests()
	theme_tests()
	art_tests()
	gameplay_tests()
	await audio_tests()
	await scenes()
	for path in files:
		DirAccess.remove_absolute(path)
		var dir := path.get_base_dir()
		while dir != folder and dir.begins_with(folder):
			DirAccess.remove_absolute(dir)
			dir = dir.get_base_dir()
	DirAccess.remove_absolute(folder)
	await process_frame
	print("SDK TESTS %d/%d" % [passed,total])
	quit(0 if passed==total else 1)
