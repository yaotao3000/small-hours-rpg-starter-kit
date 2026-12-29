extends Label
## A single stack readout for SmallHoursInventoryModel or a custom inventory.
## Use set_count() on its own, or bind_inventory() to follow SDK changes.

@export var item_id := "hp_vial"
@export var caption := "HP vial"
var _inventory: RefCounted

## Connect after instantiation. A null argument detaches this view.
func bind_inventory(model: RefCounted) -> bool:
	if model != null:
		if not model.has_signal("item_added") or not model.has_signal("item_used"):
			return false
		if not model.has_signal("restored") or not model.get("counts") is Dictionary:
			return false
	if _inventory != null:
		_inventory.disconnect("item_added", _on_item)
		_inventory.disconnect("item_used", _on_item)
		_inventory.disconnect("restored", refresh)
	_inventory = model
	if model != null:
		model.connect("item_added", _on_item)
		model.connect("item_used", _on_item)
		model.connect("restored", refresh)
	refresh()
	return true

## Manual entry point for any inventory. The label never mutates the model.
func set_count(quantity: int) -> void:
	text = "%s × %d" % [caption, quantity]

## Repaint after a save restore or a change to the selected item.
func refresh() -> void:
	var counts: Dictionary = _inventory.get("counts") if _inventory else {}
	set_count(int(counts.get(item_id, 0)))

## The SDK's add signal includes a quantity, while the use signal only sends the ID.
func _on_item(id: String, _quantity := 0) -> void:
	if id == item_id:
		refresh()
