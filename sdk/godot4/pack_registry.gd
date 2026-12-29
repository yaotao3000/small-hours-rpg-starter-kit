# Small Hours Universal Game Asset SDK v2.3.0 (MIT) · Catalog & Docs: https://small-hours-assets.vercel.app/
class_name SmallHoursPackRegistry
extends RefCounted
## Stateless, sorted discovery. Metadata stays cheap even for a library of 2K models.
## Re-scan after editor import. A manifest owns its subtree to prevent duplicate models.

const PACKS_ROOT := "res://packs"
const FIELDS := {"ui_theme":"specs_file", "icon_set":"icons_dir",
	"sprites_2d":"sprites_dir", "audio_pack":"audio_dir"}
const IMAGES := ["png","svg","jpg","jpeg","webp"]
# Maps extracted from GLBs are data, even if the artist used a small square mask.
const MAP_SUFFIXES := ["_albedo","_normal","_emission","_orm","-orm","_metallicroughness","-transmission"]
const AUDIO := ["wav","ogg","mp3"]

## Accept project-relative paths only. A manifest must never point outside the project.
static func _safe(path: Variant) -> bool:
	if not path is String or path.strip_edges().is_empty():
		return false
	var relative: String = path.trim_prefix("res://")
	if relative.is_empty():
		return false
	return not relative.is_absolute_path() and not ":" in relative and not "\\" in relative and not ".." in relative.split("/")

## Return true for structurally valid records, independent of file availability.
## v1 ui_2d is normalized on read so old buyers can keep their original manifest.
static func validate_manifest(dict: Dictionary) -> bool:
	for key in ["id","title","version","kind"]:
		if not dict.get(key) is String or dict[key].strip_edges().is_empty():
			return false
	var kind: String = dict.kind
	if kind == "ui_2d":
		kind = "ui_theme"
	for key in ["specs_file","ui_dir","icons_dir","sprites_dir","audio_dir","scene"]:
		if dict.has(key) and not _safe(dict[key]):
			return false
	if kind != "model_3d":
		return FIELDS.has(kind) and dict.has(FIELDS[kind])
	if not dict.get("models") is Array or dict.models.is_empty():
		return false
	for model in dict.models:
		if not model is Dictionary or not _safe(model.get("glb")) or model.glb.get_extension().to_lower() != "glb":
			return false
		if not model.get("name") is String or model.name.strip_edges().is_empty():
			return false
		var factor: Variant = model.get("scale",1)
		if typeof(factor) not in [TYPE_FLOAT,TYPE_INT] or factor <= 0 or not is_finite(factor):
			return false
		var count: Variant = model.get("triangles",0)
		if typeof(count) not in [TYPE_FLOAT,TYPE_INT] or count < 0 or count != int(count):
			return false
	return true

## Return sorted source paths, ignoring Finder forks, symlink loops and import sidecars.
## Exported projects can retain only .import remaps, so recover their source names.
static func files_under(folder: String, extensions: Array = []) -> PackedStringArray:
	var paths := PackedStringArray()
	_walk(folder,extensions,paths,false)
	return paths

## Stop at nested manifests during discovery, but allow ordinary directory queries through.
static func _walk(folder: String, extensions: Array, paths: PackedStringArray, stop_at_pack: bool) -> void:
	var dir := DirAccess.open(folder)
	if not dir:
		return
	if stop_at_pack and dir.file_exists("pack.json"):
		paths.append(folder.path_join("pack.json"))
		return
	var seen := {}
	for file in dir.get_files():
		if file.begins_with(".") or dir.is_link(file):
			continue
		var source := file.trim_suffix(".import")
		if not seen.has(source) and (extensions.is_empty() or source.get_extension().to_lower() in extensions):
			paths.append(folder.path_join(source))
			seen[source] = true
	for sub in dir.get_directories():
		if not sub.begins_with(".") and sub != "__MACOSX" and not dir.is_link(sub):
			_walk(folder.path_join(sub),extensions,paths,stop_at_pack)

## Resolve manifest-relative paths once. Do not mutate a caller's JSON document.
static func _read(path: String) -> Dictionary:
	var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not value is Dictionary or not validate_manifest(value):
		return {}
	var folder := path.get_base_dir()
	if value.kind == "ui_2d":
		value.kind = "ui_theme"
	for key in ["specs_file","ui_dir","icons_dir","sprites_dir","audio_dir","scene"]:
		if value.has(key) and not value[key].begins_with("res://"):
			value[key] = folder.path_join(value[key])
	if value.kind == "model_3d":
		for model in value.models:
			if not model.glb.begins_with("res://"):
				model.glb = folder.path_join(model.glb)
	return value

## Count source assets, excluding manifests and engine-generated files.
static func _count(pack: Dictionary) -> int:
	var total := 0
	for key in ["icons_dir","ui_dir","sprites_dir","audio_dir"]:
		if pack.has(key):
			total += files_under(pack[key], AUDIO if key == "audio_dir" else IMAGES).size()
	if pack.kind == "ui_theme" and not pack.has("ui_dir"):
		var folder: String = pack.specs_file.get_base_dir()
		var sub := "ui_themes" if pack.specs_file.ends_with(".json") else "ui_kit"
		total += files_under(folder.path_join(sub),IMAGES).size()
	if pack.kind == "model_3d":
		total += pack.models.size()
	return total

## Infer plain icon drops from square PNG headers without decoding full images.
## Explicit sprite folder names take precedence over this best-effort size rule.
static func _icon_candidate(path: String) -> bool:
	var lower := path.get_base_dir().to_lower()
	for token in ["sprite","portrait","tile","backdrop","texture","pixel","frame"]:
		if token in lower:
			return false
	if path.get_extension().to_lower() == "svg":
		return true
	if path.get_extension().to_lower() != "png" or not FileAccess.file_exists(path):
		return false
	var input := FileAccess.open(path,FileAccess.READ)
	if not input or input.get_length() < 24:
		return false
	input.big_endian = true
	input.seek(16)
	var width := input.get_32()
	return width in [32,64,128,256] and input.get_32() == width

## Return every declared pack and each family of loose assets under root.
## Multiple asset types may share a download. Never infer sprites from PBR maps.
static func discover_all(root: String = PACKS_ROOT) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var paths := PackedStringArray()
	_walk(root,[],paths,true)
	var groups := {}
	for path in paths:
		var folder := path.get_base_dir()
		var file := path.get_file()
		# A valid explicit record replaces inference for this subtree only. A broken
		# record stays isolated so a typo cannot import a second copy of a paid pack.
		if file == "pack.json":
			var record := _read(path)
			if not record.is_empty():
				record.asset_count = _count(record)
				result.append(record)
			continue
		var relative := path.trim_prefix(root + "/")
		var parts := relative.split("/")
		var base := root.path_join(parts[0]) if parts.size() > 1 else root
		var ext := file.get_extension().to_lower()
		var kind := ""
		var extra := {}
		if file in ["UI_9Slice_Specs_Complete.json","UI_9Slice_Specs.txt"]:
			kind = "ui_theme"
			base = folder
			extra.specs_file = path
			extra.ui_dir = folder.path_join("ui_themes" if ext == "json" else "ui_kit")
			if not DirAccess.dir_exists_absolute(extra.ui_dir):
				extra.ui_dir = folder
		elif ext == "glb":
			kind = "model_3d"
		elif ext in AUDIO:
			kind = "audio_pack"
			extra.audio_dir = base
		elif ext in IMAGES:
			var lower := relative.to_lower()
			if "/ui_themes/" in lower or "/ui_kit/" in lower or "/textures/" in lower:
				continue
			# Godot may extract PBR siblings when a raw GLB is first imported.
			var stem := lower.get_basename()
			if MAP_SUFFIXES.any(func(suffix: String) -> bool: return stem.ends_with(suffix)):
				continue
			kind = "sprites_2d"
			# Preserve the icon root above category folders, otherwise the category
			# name would disappear when the atlas computes a relative path.
			var cursor := root
			for i in parts.size()-1:
				cursor = cursor.path_join(parts[i])
				var segment := parts[i].to_lower()
				if "icon" in segment or segment in ["64x64","128x128","256x256","01_weapons","06_skills"]:
					kind = "icon_set"
					base = cursor if "icon" in segment else base
					break
			if kind == "sprites_2d" and _icon_candidate(path):
				kind = "icon_set"
				base = folder
			extra[FIELDS[kind]] = base
		else:
			continue
		var key := base.trim_prefix(root + "/") + ":" + kind
		if not groups.has(key):
			groups[key] = {"kind":kind,"id":key,"title":base.get_file().capitalize(),
				"version":"raw","asset_count":0,"models":[]}
			groups[key].merge(extra)
		var pack: Dictionary = groups[key]
		pack.asset_count += 1
		if kind == "model_3d":
			pack.models.append({"glb":path,"name":file.get_basename().capitalize(),"scale":1.0})
		elif kind == "ui_theme":
			pack.asset_count = _count(pack)
	for record in groups.values():
		result.append(record)
	result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.id < b.id)
	return result

## Filter by canonical family name. Unknown kinds return an empty typed array.
static func get_packs_by_kind(kind: String) -> Array[Dictionary]:
	return discover_all().filter(func(pack: Dictionary) -> bool: return pack.kind == kind)

## Flatten model lists and preserve the owning pack ID for attribution.
static func discover_models() -> Array[Dictionary]:
	var models: Array[Dictionary] = []
	for pack in get_packs_by_kind("model_3d"):
		for model in pack.models:
			var copy: Dictionary = model.duplicate()
			copy.pack_id = pack.id
			models.append(copy)
	return models

## Include UI bundles with an embedded icon collection as well as standalone sets.
static func discover_icon_dirs() -> PackedStringArray:
	var dirs := PackedStringArray()
	for pack in discover_all():
		if pack.has("icons_dir") and not pack.icons_dir in dirs:
			dirs.append(pack.icons_dir)
	return dirs

## Return spec-bearing packs. One Complete file can describe several visual themes.
static func discover_ui_themes() -> Array[Dictionary]:
	return get_packs_by_kind("ui_theme")
