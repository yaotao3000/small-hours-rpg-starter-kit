extends SceneTree
## Run after import with --headless or with a real renderer. Never open storefront links.
## Set SMALL_HOURS_07_CAPTURE to an existing directory to keep the full-resolution frames.
const SHOWCASE := preload("res://examples/godot4/07_3d_dual_season_modular_showcase/showcase.tscn")
var checks := 0
var failures := 0
var render := DisplayServer.get_name() != "headless"

## Defer input until the root viewport is ready.
func _initialize() -> void:
	_run.call_deferred()

## Always report failures, including when assertions are compiled out.
func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(description)

## Send both halves of the event through the real keyboard path.
func press(code: Key) -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.pressed = down
		root.push_input(key, true)
	await process_frame

## Test the F5 path by hit testing the real tab. Stub all external navigation first.
func open_harbor(hub: Control) -> void:
	hub.open_url = func(_url: String) -> void: check(false, "Unexpected URL")
	root.add_child(hub)
	await process_frame
	for down in [true, false]:
		var click := InputEventMouseButton.new()
		click.position = Vector2(1050,52)
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		root.push_input(click, true)
		await process_frame

## Check every named surface on every authored level, including reordered LOD1 slots.
func finishes(scene: Control, season: String) -> bool:
	for module in scene.modules:
		for part in [module.detail, module.proxy_mesh, module.far_mesh]:
			for i in part.mesh.get_surface_count():
				var mat := part.get_active_material(i) as ORMMaterial3D
				if not mat or not mat.orm_texture or not mat.normal_texture:
					return false
				if mat.resource_name != season + " " + part.mesh.surface_get_name(i):
					return false
	return true

## Save unmodified frames on request. Use a small readback for pixel comparisons.
func frame(stem: String) -> Image:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.get_size() == Vector2i(1920,1080), "Full HD " + stem)
	var folder := OS.get_environment("SMALL_HOURS_07_CAPTURE")
	if folder:
		check(image.save_jpg(folder.path_join(stem+".jpg"),0.93) == OK, "Write " + stem)
	image.resize(160,90,Image.INTERPOLATE_BILINEAR)
	return image

## Compare inside the exhibit, away from the changing badges and toolbar.
func changed(a: Image, b: Image, rect: Rect2i) -> int:
	var pixels := 0
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var diff := a.get_pixel(x,y) - b.get_pixel(x,y)
			if absf(diff.r)+absf(diff.g)+absf(diff.b) > 0.20:
				pixels += 1
	return pixels

## Exercise the same packed scene in both launchers and verify the add-on drives the LODs.
func _run() -> void:
	var main: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	var hub = main.instantiate()
	await open_harbor(hub)
	var scene: Control = hub.exhibit
	check(scene.scene_file_path == SHOWCASE.resource_path, "One click from F5")
	if failures:
		hub.free()
		quit(1)
		return
	# Freeze orbital time for reproducible A/B comparisons. Key events still run normally.
	scene.set_process(false)
	scene._angle = 0.31
	scene._orbit()
	check(scene.bays.size() == 1 and scene.modules.size() == 5, "Ship and starter pier")
	check(scene.triangles == [64256,21912,6192], "Triangle totals from shipped meshes")
	check(finishes(scene,"Autumn"), "Autumn PBR")
	var autumn: Image
	var winter: Image
	if render:
		autumn = await frame("sdk-3d-autumn")
	await press(KEY_M)
	check(scene.winter and scene.swaps == 1 and scene._count.text == "1 swap", "M count")
	check(finishes(scene,"Winter") and scene._mood.text == "Winter frost", "M all surfaces")
	if render:
		winter = await frame("winter")
		check(changed(autumn,winter,Rect2i(47,41,67,24)) > 500, "Visible season change")
	await press(KEY_G)
	check(scene.bays.size() == 2 and scene.modules.size() == 9, "G builds a whole bay")
	check(scene.bays[1].position - scene.bays[0].position == Vector3(4,0,0), "4 m pitch")
	check(finishes(scene,"Winter") and scene.swaps == 1, "New bay inherits winter")
	check(scene.triangles == [70984,24572,7176], "New bay included in triangle totals")
	if render:
		var extended := await frame("sdk-3d-winter")
		check(changed(winter,extended,Rect2i(40,54,50,23)) > 125, "Visible bay extension")
	# Compare draw statistics independently of the HUD. The water adds two triangles.
	var submitted := [0,0,0]
	for index in [1,2,0]:
		await press(KEY_L)
		check(scene.lod == index and scene._stats.text.begins_with("LOD%d" % index), "L updates HUD")
		var hits := 0
		for module in scene.modules:
			var parts := [module.detail,module.proxy_mesh,module.far_mesh]
			for part in parts:
				var center: Vector3 = part.to_global(part.custom_aabb.get_center())
				var distance: float = scene.camera.position.distance_to(center)
				if distance >= part.visibility_range_begin and (part.visibility_range_end == 0 or distance < part.visibility_range_end):
					check(part == parts[index], "Correct native visibility range")
					hits += 1
		check(hits == scene.modules.size(), "Exactly one LOD per module")
		if render:
			var sample := await frame("lod%d" % index)
			submitted[index] = root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
			check(changed(winter,sample,Rect2i(40,54,50,23)) > 100, "Pier rendered at LOD%d" % index)
	if render:
		print("Visible primitives at LOD0/1/2 ", submitted)
		check(submitted[0] > submitted[1] and submitted[1] > submitted[2] and submitted[2] > 0, "GPU uses lighter meshes")
	var first = scene.modules[0]
	first.far_at = first.switch_at
	check(not first.configure_ranges() and first.far_mesh.visibility_range_begin == 32.0, "Reject overlap before writing")
	first.far_at = 32.0
	check(first.configure_ranges(), "Restore valid ranges")
	await press(KEY_C)
	check(scene.inspecting and scene.camera.fov > 70, "C to walk")
	await press(KEY_C)
	check(not scene.inspecting and scene.camera.fov < 60, "C to orbit")
	await press(KEY_M)
	check(finishes(scene,"Autumn") and scene.swaps == 2, "Round trip")
	for i in scene.MAX_BAYS:
		await press(KEY_G)
	check(scene.bays.size() == scene.MAX_BAYS and scene._extend.disabled, "Bounded expansion")
	hub.free()
	var legacy = load("res://core/godot4/unified_launcher.tscn").instantiate()
	root.add_child(legacy)
	legacy._show_mode(2)
	check(legacy._showcase.scene_file_path == SHOWCASE.resource_path, "Legacy launcher")
	legacy.free()
	await process_frame
	print("EXAMPLE 07 ", checks-failures, "/", checks, " · ", DisplayServer.get_name())
	quit(1 if failures else 0)
