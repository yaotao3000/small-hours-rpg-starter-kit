class_name SmallHoursPackRegistry
extends RefCounted
## Discovers all Small Hours drop-in packs (free starters or paid DLC packs)
## stored under res://packs/<pack_id>/pack.json with zero code changes.

const PACKS_ROOT := "res://packs"

static func discover_all() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var dir := DirAccess.open(PACKS_ROOT)
	if dir == null:
		return results
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if dir.current_is_dir() and not entry.begins_with("."):
			var manifest_path := "%s/%s/pack.json" % [PACKS_ROOT, entry]
			if FileAccess.file_exists(manifest_path):
				var text := FileAccess.get_file_as_string(manifest_path)
				var parsed: Variant = JSON.parse_string(text)
				if parsed is Dictionary:
					results.append(parsed)
		entry = dir.get_next()
	dir.list_dir_end()
	results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return String(a.get("id", "")) < String(b.get("id", ""))
	)
	return results

static func discover_models() -> Array[Dictionary]:
	var models: Array[Dictionary] = []
	for pack in discover_all():
		if String(pack.get("kind", "")) == "model_3d":
			for m in pack.get("models", []):
				if m is Dictionary:
					var rec: Dictionary = (m as Dictionary).duplicate()
					rec["pack_id"] = pack.get("id", "")
					models.append(rec)
	return models
