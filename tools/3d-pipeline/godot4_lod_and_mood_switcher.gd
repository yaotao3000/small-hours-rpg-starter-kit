extends Node
## Pair two independently authored MeshInstance3D siblings at the same transform.
## Godot evaluates their visibility ranges per camera. No script runs per frame.

@export var detail: MeshInstance3D
@export var proxy_mesh: MeshInstance3D
@export_range(0.1, 10000.0, 0.1, "or_greater", "suffix:m") var switch_at := 35.0
## Zero keeps the last LOD visible indefinitely.
@export_range(0.0, 10000.0, 0.1, "or_greater", "suffix:m") var cull_at := 120.0
## An unset finish restores the mesh's own surface materials.
@export var primary: Material
@export var alternate: Material
@export var use_alternate := false:
	set(value):
		use_alternate = value
		if is_node_ready():
			_apply_finish()

## Apply exported values once the referenced children or siblings are ready.
func _ready() -> void:
	configure_ranges()
	_apply_finish()

## Call again after changing distances. Reject invalid pairs before touching either mesh.
func configure_ranges() -> bool:
	if not is_instance_valid(detail) or detail == proxy_mesh:
		return false
	if not is_finite(cull_at) or cull_at < 0.0:
		return false
	if is_instance_valid(proxy_mesh):
		if not is_finite(switch_at) or switch_at <= 0.0 or (cull_at > 0.0 and cull_at <= switch_at):
			return false
		_set_range(proxy_mesh, switch_at, cull_at)
		_set_range(detail, 0.0, switch_at)
	else:
		_set_range(detail, 0.0, cull_at)
	return true

## Use matching hard boundaries. The renderer measures from the world AABB center.
func _set_range(target: MeshInstance3D, start: float, end: float) -> void:
	target.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	target.visibility_range_begin_margin = 0.0
	target.visibility_range_end_margin = 0.0
	target.visibility_range_begin = start
	target.visibility_range_end = end

## Swap existing resources without duplicating a material or modifying shared mesh data.
func toggle_mood() -> void:
	use_alternate = not use_alternate

## A material override covers all surfaces of the instance. Assign null to clear it.
func _apply_finish() -> void:
	var finish: Material = alternate if use_alternate else primary
	if is_instance_valid(detail):
		detail.material_override = finish
	if is_instance_valid(proxy_mesh):
		proxy_mesh.material_override = finish
