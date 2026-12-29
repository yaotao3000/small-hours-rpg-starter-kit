# Small Hours Universal Game Asset SDK v2.3.0 (MIT) · Catalog & Docs: https://small-hours-assets.vercel.app/
class_name SmallHoursInventoryModel
extends RefCounted
## UI-independent inventory. Equipment references owned stacks, so equipping never
## changes ownership. All signals fire after mutation and report committed values.

## A stack grew by quantity. Query counts[id] for its new total.
signal item_added(id: String, quantity: int)
## One consumable was spent and the vitals have already changed.
signal item_used(id: String)
## The named slot now points to id, or an empty string after removal.
signal equipment_changed(slot: String, id: String)
## The new balance, including zero.
signal gold_changed(total: int)
## A complete validated snapshot replaced the previous state. Rebuild UI once.
signal restored

const SLOTS := ["helm","weapon","shield","armor","ring","boots"]
const STATS := ["attack","guard","magic"]
const LIMIT := 2147483647
var counts := {}
var equipment := {}
var definitions := {}
var gold := 0
var hp := 62
var mp := 48
var xp := 0

## Validate integer JSON values, which Godot reads as doubles. Reject fractional stacks.
static func _number(value: Variant, maximum := LIMIT) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(value) and value >= 0 and value <= maximum and int(value) == value

## Item effects are nonnegative. Gear and consumables are disjoint by construction.
static func _valid(definition: Dictionary) -> bool:
	var slot: Variant = definition.get("slot","")
	if slot != "" and slot not in SLOTS:
		return false
	for key in definition:
		if key == "slot":
			continue
		if key not in (STATS if slot else ["hp","mp","xp"]) or not _number(definition[key]):
			return false
	return true

## Validate a proposed addition without mutation. Empty definitions preserve existing data.
func can_add(id: String, quantity := 1, definition := {}) -> bool:
	return not id.strip_edges().is_empty() and quantity > 0 and quantity <= LIMIT-counts.get(id,0) and _valid(definition) and (definition.is_empty() or not definitions.has(id) or definitions[id] == definition)

## Stack quantity or create an item with effects/gear stats. Return false on conflicts.
func add_item(id: String, quantity := 1, definition := {}) -> bool:
	if not can_add(id,quantity,definition):
		return false
	if not definitions.has(id):
		definitions[id] = definition.duplicate()
	counts[id] = int(counts.get(id,0)) + quantity
	item_added.emit(id,quantity)
	return true

## Spend or earn delta. Reject overdrafts and overflow instead of losing currency.
func change_gold(delta: int) -> bool:
	if delta < -gold or delta > LIMIT-gold:
		return false
	gold += delta
	gold_changed.emit(gold)
	return true

## Apply one stack effect. Do not waste a potion at full health or consume equipment.
func use_item(id: String) -> bool:
	if counts.get(id,0) < 1:
		return false
	var item: Dictionary = definitions[id]
	var health := mini(100,hp + int(item.get("hp",0)))
	var mana := mini(80,mp + int(item.get("mp",0)))
	var experience := mini(LIMIT,xp + int(item.get("xp",0)))
	if health == hp and mana == mp and experience == xp:
		return false
	hp = health
	mp = mana
	xp = experience
	counts[id] -= 1
	item_used.emit(id)
	return true

## Equip a known item in its declared slot, replacing the previous reference.
func equip(id: String) -> bool:
	var slot: String = definitions.get(id,{}).get("slot","")
	if not slot in SLOTS or counts.get(id,0) < 1:
		return false
	equipment[slot] = id
	equipment_changed.emit(slot,id)
	return true

## Remove only the slot reference. Return false when already empty.
func unequip(slot: String) -> bool:
	if not equipment.erase(slot):
		return false
	equipment_changed.emit(slot,"")
	return true

## Return a fresh dictionary with attack, guard and magic summed across all six slots.
func stats() -> Dictionary:
	var total := {"attack":0,"guard":0,"magic":0}
	for id in equipment.values():
		for stat in STATS:
			total[stat] += int(definitions[id].get(stat,0))
	return total

## Write a sibling temporary file and replace on success. Same-volume rename avoids
## exposing a half-written save. Return the OS error so callers can report disk failure.
func save_to_file(path: String) -> Error:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if not file:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify({"schema":1,"counts":counts,"equipment":equipment,
		"definitions":definitions,"hp":hp,"mp":mp,"xp":xp,"gold":gold}))
	file.flush()
	var status := file.get_error()
	file.close()
	if status == OK:
		status = DirAccess.rename_absolute(temp,path)
	if status != OK:
		DirAccess.remove_absolute(temp)
	return status

## Validate the entire save, including every gear reference, before swapping state.
## Return ERR_INVALID_DATA on corruption without modifying the active character.
func load_from_file(path: String) -> Error:
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or data.get("schema") != 1:
		return ERR_INVALID_DATA
	for key in ["counts","equipment","definitions"]:
		if not data.get(key) is Dictionary:
			return ERR_INVALID_DATA
	if not _number(data.get("gold")) or not _number(data.get("xp")) or not _number(data.get("hp"),100) or not _number(data.get("mp"),80):
		return ERR_INVALID_DATA
	if data.counts.size() != data.definitions.size():
		return ERR_INVALID_DATA
	for id in data.counts:
		if id.strip_edges().is_empty() or not _number(data.counts[id]) or not data.definitions.get(id) is Dictionary or not _valid(data.definitions[id]):
			return ERR_INVALID_DATA
		data.counts[id] = int(data.counts[id])
		for key in data.definitions[id]:
			if key != "slot":
				data.definitions[id][key] = int(data.definitions[id][key])
	# A gear reference must still name an owned item in its original slot. This
	# prevents a damaged save from applying one weapon bonus six times.
	for slot in data.equipment:
		var id: Variant = data.equipment[slot]
		if slot not in SLOTS or data.counts.get(id,0) < 1 or data.definitions[id].get("slot") != slot:
			return ERR_INVALID_DATA
	counts = data.counts
	definitions = data.definitions
	equipment = data.equipment
	gold = int(data.gold)
	hp = int(data.hp)
	mp = int(data.mp)
	xp = int(data.xp)
	restored.emit()
	return OK
