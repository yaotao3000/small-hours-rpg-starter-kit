# Small Hours Universal Game Asset SDK v2.2.0 (MIT) · Catalog & Docs: https://small-hours-assets.vercel.app/
class_name SmallHoursThemeEngine
extends RefCounted
## Owns per-instance skin caches. Call refresh after new imports, never per frame.
## Border order is always left, top, right, bottom in this API.

const DEFAULT := "lantern_walnut"
## Maps theme IDs to stem → {path, size, margins}. Useful for inspection tools.
var specs := {}
var _boxes := {}
var _themes := {}

## Start with discovered skins so apply_theme_to_tree needs no initialization ceremony.
func _init() -> void:
	refresh()

## Rebuild metadata, giving Complete records priority over the free starter.
func refresh() -> void:
	specs.clear()
	_boxes.clear()
	_themes.clear()
	var packs := SmallHoursPackRegistry.discover_ui_themes()
	for extension in ["txt","json"]:
		for pack in packs:
			if pack.specs_file.get_extension() == extension:
				parse_specs(pack.specs_file,pack.get("ui_dir",""))

## Read the documented TXT columns or version-one Complete JSON. Return accepted row count.
## ui_dir locates the free PNGs. Complete paths are relative to the manifest itself.
func parse_specs(path: String, ui_dir := "") -> int:
	if not FileAccess.file_exists(path):
		return 0
	var source := FileAccess.get_file_as_string(path)
	var count := 0
	if path.get_extension() == "json":
		var data: Variant = JSON.parse_string(source)
		if not data is Dictionary or data.get("version") != 1 or not data.get("sprites") is Array:
			return 0
		for row in data.sprites:
			if not row is Dictionary or not row.get("path") is String:
				continue
			var parts: PackedStringArray = row.path.split("/")
			if parts.size() != 3 or parts[0] != "ui_themes" or ".." in row.path or "\\" in row.path:
				continue
			var values := PackedInt32Array()
			for key in ["width","height","left","top","right","bottom"]:
				if typeof(row.get(key)) in [TYPE_FLOAT,TYPE_INT] and row[key] == int(row[key]):
					values.append(int(row[key]))
			if _register(parts[1],path.get_base_dir().path_join(row.path),values):
				count += 1
	else:
		# Anchor the match so the recipe and explanatory text cannot become assets.
		var pattern := RegEx.create_from_string(r"(?m)^([\w-]+\.png)\s+(\d+)\s*x\s*(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s*$")
		for row in pattern.search_all(source):
			var values := PackedInt32Array()
			for column in range(2,8):
				values.append(row.get_string(column).to_int())
			var folder := ui_dir if ui_dir else path.get_base_dir().path_join("ui_kit")
			if _register(DEFAULT,folder.path_join(row.get_string(1)),values):
				count += 1
	if count:
		_boxes.clear()
		_themes.clear()
	return count

## Require at least one stretchable center pixel in each dimension.
func _register(id: String, path: String, v: PackedInt32Array) -> bool:
	if id.is_empty() or v.size() != 6 or not path.ends_with(".png"):
		return false
	for n in v:
		if n < 0:
			return false
	if v[2]+v[4] >= v[0] or v[3]+v[5] >= v[1]:
		return false
	if not specs.has(id):
		specs[id] = {}
	specs[id][path.get_file().get_basename()] = {"path":path,"size":Vector2i(v[0],v[1]),
		"margins":Vector4i(v[2],v[3],v[4],v[5])}
	return true

## Return a shared style for stem and theme, or null for unavailable artwork.
## Duplicate before editing. Content padding is separate from the source texture cuts.
func style(stem: String, theme_id := DEFAULT) -> StyleBoxTexture:
	var key := theme_id + "/" + stem
	if _boxes.has(key):
		return _boxes[key]
	var row: Dictionary = specs.get(theme_id,{}).get(stem,{})
	if row.is_empty() or not ResourceLoader.exists(row.path):
		return null
	var box := StyleBoxTexture.new()
	box.texture = load(row.path)
	if not box.texture or box.texture.get_size() != Vector2(row.size):
		return null
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		box.set_texture_margin(side,row.margins[side])
		box.set_content_margin(side,0)
	_boxes[key] = box
	return box

## Return a cached inheritable Theme. Missing optional parts fall back to Godot defaults.
func build_theme(theme_id := DEFAULT) -> Theme:
	if _themes.has(theme_id):
		return _themes[theme_id]
	if not specs.has(theme_id):
		return null
	var result := Theme.new()
	# Keys follow the receiving Control type. A texture named bar_hp_fill becomes
	# ProgressBar.fill, while the slider uses the same thumb in all pointer states.
	var mapping := {
		"PanelContainer":{"panel":"parchment_window"}, "TooltipPanel":{"panel":"tooltip"},
		"Button":{"normal":"button_gold_normal","hover":"button_gold_hover",
			"pressed":"button_gold_pressed","hover_pressed":"button_gold_pressed","disabled":"button_gold_disabled"},
		"ProgressBar":{"background":"bar_empty","fill":"bar_hp_fill"},
		"HSlider":{"slider":"slider_track","grabber_area":"slider_fill","grabber_area_highlight":"slider_fill"},
		"TabContainer":{"panel":"parchment_window","tab_selected":"tab_active",
			"tab_unselected":"tab_inactive","tab_hovered":"tab_active","tab_disabled":"tab_inactive"}}
	for control in mapping:
		for state in mapping[control]:
			var box := style(mapping[control][state],theme_id)
			if box and control == "HSlider":
				# HSlider asks for the minimum height. Zero padding would hide the rail.
				box = box.duplicate()
				box.content_margin_top = box.texture.get_height()*0.5
				box.content_margin_bottom = box.content_margin_top
			if box:
				result.set_stylebox(state,control,box)
	# CheckBox inherits Button. Suppress its gold backing to keep the glyph separate.
	for state in mapping.Button:
		result.set_stylebox(state,"CheckBox",StyleBoxEmpty.new())
	for control in ["HSlider","CheckBox"]:
		var icons := {"grabber":"slider_thumb","grabber_highlight":"slider_thumb","grabber_disabled":"slider_thumb"}
		if control == "CheckBox":
			icons = {"checked":"checkbox_on","unchecked":"checkbox_off",
				"checked_disabled":"checkbox_on","unchecked_disabled":"checkbox_off"}
		for state in icons:
			var box := style(icons[state],theme_id)
			if box:
				result.set_icon(state,control,box.texture)
	for color in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		result.set_color(color,"Button",Color("361d18"))
	_themes[theme_id] = result
	return result

## Apply in one assignment so children with local overrides keep them. False leaves root intact.
func apply_theme_to_tree(root: Control, theme_id: String) -> bool:
	var skin := build_theme(theme_id)
	if not skin or not is_instance_valid(root):
		return false
	root.theme = skin
	return true
