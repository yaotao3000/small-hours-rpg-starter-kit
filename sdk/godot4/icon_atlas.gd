# Small Hours Universal Game Asset SDK v2.3.0 (MIT) · Catalog & Docs: https://small-hours-assets.vercel.app/
class_name SmallHoursIconAtlas
extends RefCounted
## Logical icon catalog. Only requested textures reach the GPU.
## One lowercase filename stem can have several native resolutions.

var _paths := {}
var _categories := {}
var _cache := {}
var _skins: SmallHoursThemeEngine
## Change this ID before constructing slots to use a different collection of frames.
var theme_id := "lantern_walnut"

## Discover all icon sources automatically. A caller may also index extra directories.
func _init() -> void:
	index_dir("res://icons_64x64")
	for folder in SmallHoursPackRegistry.discover_icon_dirs():
		index_dir(folder)

## Merge a flat or nested directory. Later records override only the same pixel size.
func index_dir(folder: String) -> void:
	var size_pattern := RegEx.create_from_string(r"(?i)(?:^|[/_-])(\d+)x\d+(?:/|$)")
	for path in SmallHoursPackRegistry.files_under(folder,["png","svg"]):
		var id := path.get_file().get_basename().to_lower()
		var category := ""
		if folder.get_file().left(2).is_valid_int() and "_" in folder.get_file():
			category = folder.get_file().to_lower()
		var relative := path.trim_prefix(folder.trim_suffix("/") + "/")
		for part in relative.split("/"):
			if part != path.get_file() and not size_pattern.search(part):
				category = part.to_lower()
		var pixels := 64
		var sizes := size_pattern.search_all(path)
		if sizes:
			pixels = sizes.back().get_string(1).to_int()
		elif path.get_extension().to_lower() == "png" and FileAccess.file_exists(path):
			# PNG IHDR stores width at byte 16, big endian. Avoid decoding 600 RGBA bitmaps.
			var file := FileAccess.open(path,FileAccess.READ)
			if file and file.get_length() >= 24:
				file.big_endian = true
				file.seek(16)
				pixels = file.get_32()
		if not _paths.has(id):
			_paths[id] = {}
			_categories[id] = []
		_paths[id][pixels] = path
		if category and category not in _categories[id]:
			_categories[id].append(category)

## Prefer exact pixels, then the smallest larger variant, then the largest smaller one.
## Unknown IDs return null so a caller may substitute a game-specific placeholder.
func get_icon(icon_id: String, preferred_size := 64) -> Texture2D:
	var variants: Dictionary = _paths.get(icon_id.to_lower(),{})
	# Sort candidate metadata first. A 64 px request should never allocate
	# a 256 px texture just to compare dimensions.
	var sizes := variants.keys()
	sizes.sort()
	# Missing large files should not hide an available lower-resolution source.
	var candidates := sizes.filter(func(n: int) -> bool: return n >= preferred_size)
	sizes.reverse()
	candidates.append_array(sizes.filter(func(n: int) -> bool: return n < preferred_size))
	for pixels in candidates:
		var path: String = variants[pixels]
		if not ResourceLoader.exists(path):
			continue
		if not _cache.has(path):
			_cache[path] = load(path)
		if _cache[path]:
			return _cache[path]
	return null

## Return sorted IDs. category matches the nearest non-resolution folder.
func list_icons(category := "") -> PackedStringArray:
	var result := PackedStringArray()
	for id in _paths:
		if category.is_empty() or category.to_lower() in _categories[id]:
			result.append(id)
	result.sort()
	return result

## Case-insensitive substring search. Spaces also match underscores in filenames.
func search_icons(query: String) -> PackedStringArray:
	var result := PackedStringArray()
	var term := query.strip_edges().to_lower().replace(" ","_")
	for id in list_icons():
		if term.is_empty() or term in id:
			result.append(id)
	return result

## Return an unparented 88 px slot with a centered 64 px image and 12 px gutters.
## Decorative children ignore mouse input so an enclosing button owns the hit area.
func build_rarity_slot(icon_id: String, rarity := "normal") -> TextureRect:
	if not _skins:
		_skins = SmallHoursThemeEngine.new()
	var frame := TextureRect.new()
	var suffix: String = {"gold":"rarity_gold","arcane":"rarity_arcane"}.get(rarity,rarity)
	var box := _skins.style("slot_" + suffix,theme_id)
	if not box:
		box = _skins.style("slot_normal")
	frame.texture = box.texture if box else null
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.custom_minimum_size = Vector2(88,88)
	var icon := TextureRect.new()
	icon.texture = get_icon(icon_id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 12
	icon.offset_top = 12
	icon.offset_right = -12
	icon.offset_bottom = -12
	return frame
