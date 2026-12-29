extends SceneTree
## Run with --headless --script res://verification/test_addon.gd after import.
## Also works when copied into an otherwise empty project containing only the add-on.

const SWITCHER = preload("res://addons/small_hours_sdk/godot4_lod_and_mood_switcher.gd")
const COUNTER = preload("res://addons/small_hours_sdk/rpg_adapter.gd")
const INVENTORY := "res://sdk/godot4/inventory_model.gd"

var failures := 0
var checks := 0

## Defer attachment until the scene root is ready.
func _initialize() -> void:
	_test.call_deferred()

## Return a failing process status even outside debug builds.
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

## Exercise native ranges, reference reuse and both ways to drive the label.
func _test() -> void:
	var detail := MeshInstance3D.new()
	var proxy := MeshInstance3D.new()
	var component := SWITCHER.new()
	component.detail = detail
	component.proxy_mesh = proxy
	component.primary = StandardMaterial3D.new()
	component.alternate = StandardMaterial3D.new()
	root.add_child(detail)
	root.add_child(proxy)
	root.add_child(component)
	_check(not component.is_processing(), "No per-frame script")
	_check(detail.material_override == component.primary, "Initial finish")
	_check(detail.visibility_range_end == 35.0 and proxy.visibility_range_begin == 35.0, "LOD boundary")
	_check(proxy.visibility_range_end == 120.0, "Far cull")
	component.toggle_mood()
	_check(detail.material_override == component.alternate and proxy.material_override == component.alternate, "Shared finish")
	component.primary = null
	component.toggle_mood()
	_check(detail.material_override == null and proxy.material_override == null, "Clear override")
	component.cull_at = 10.0
	_check(not component.configure_ranges() and proxy.visibility_range_end == 120.0, "Reject invalid distances")
	component.cull_at = 0.0
	_check(component.configure_ranges() and proxy.visibility_range_end == 0.0, "Infinite proxy range")
	component.proxy_mesh = null
	component.cull_at = 50.0
	_check(component.configure_ranges() and detail.visibility_range_end == 50.0, "Single mesh")
	var label := COUNTER.new()
	root.add_child(label)
	label.set_count(3)
	_check(label.text == "HP vial × 3", "Standalone count")
	_check(not label.bind_inventory(RefCounted.new()), "Reject incompatible model")
	if ResourceLoader.exists(INVENTORY):
		var bag: RefCounted = load(INVENTORY).new()
		_check(label.bind_inventory(bag), "Attach SDK model")
		bag.add_item("hp_vial", 3, {"hp": 30})
		_check(label.text == "HP vial × 3", "Added")
		bag.use_item("hp_vial")
		_check(label.text == "HP vial × 2", "Used")
		bag.counts["hp_vial"] = 7
		bag.restored.emit()
		_check(label.text == "HP vial × 7", "Restored")
		label.bind_inventory(null)
		bag.add_item("hp_vial")
		_check(label.text == "HP vial × 0", "Detached")
	for node in [component, detail, proxy, label]:
		node.free()
	print("ADDON ", "PASS" if not failures else "FAIL", " · ", checks, " checks")
	quit(1 if failures else 0)
