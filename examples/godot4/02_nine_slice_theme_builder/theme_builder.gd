extends "res://examples/godot4/workbench.gd"
## Nine-slice laboratory. The table and the preview read from the same live spec.
var engine := SmallHoursThemeEngine.new()
var _id := "lantern_walnut"
var _key := "parchment_window"
var _preview := Panel.new()
var _area := Control.new()
var _size_label: Label
var _table := VBoxContainer.new()
var _bar := ProgressBar.new()
var _samples: Array[Button] = []

## Keep the hub furniture outside the themed subtree so only the sample changes.
func _ready() -> void:
	var hint := "Resize the art and compare the preserved corners with the source cuts."
	if engine.specs.size() == 1:
		hint = "1/3 themes installed · Drop in Complete UI for Moonlit Arcane & Emerald Grove"
	heading("Nine-slice workshop",hint)
	var x := 1850-engine.specs.size()*242
	for id in engine.specs:
		chip(self,id.capitalize(),x,160,228,_switch.bind(id),true)
		x += 242
	card(self,70,262,1060,759)
	place(self,_area,70,262,1060,759)
	var keys := ["parchment_window","walnut_header","tooltip"]
	for i in keys.size():
		chip(self,keys[i].capitalize(),110+i*335,295,307,_pick.bind(keys[i]))
	place(_area,_preview,0,0,720,240)
	_size_label = words(_area,"",0,82,1060,335,32,CREAM,UI,true,7)
	var labels := ["Width","Height","Fill"]
	for i in labels.size():
		var y := 422+i*56
		caption(_area,labels[i],40,y,165)
		var slider := HSlider.new()
		slider.min_value = [160,96,0][i]
		slider.max_value = [965,285,100][i]
		slider.value = [720,240,64][i]
		place(_area,slider,199,y-4,785,43)
		slider.mouse_filter = MOUSE_FILTER_STOP
		slider.value_changed.connect(_resize.bind(i))
	place(_area,_bar,40,615,592,30)
	_bar.show_percentage = false
	_bar.value = 64
	var toggle := CheckBox.new()
	toggle.text = "Show dimensions"
	toggle.button_pressed = true
	toggle.toggled.connect(_size_label.set_visible)
	place(_area,toggle,684,602,333,54)
	toggle.mouse_filter = MOUSE_FILTER_STOP
	for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color","font_hover_pressed_color"]:
		toggle.add_theme_color_override(state,Color(CREAM))
	toggle.add_theme_font_size_override("font_size",22)
	for i in 4:
		var btn := Button.new()
		btn.text = ["Normal","Hover","Pressed","Disabled"][i]
		btn.disabled = i == 3
		btn.add_theme_font_size_override("font_size",22)
		place(_area,btn,40+i*250,674,227,54)
		btn.mouse_filter = MOUSE_FILTER_STOP
		btn.pressed.connect(func() -> void: _bar.value = fmod(_bar.value+10,101))
		_samples.append(btn)
	var p := card(self,1156,262,694,759)
	caption(p,"SOURCE FILE",32,30,360,JADE)
	caption(p,"L      T      R      B",442,30,240,JADE)
	var scroll := ScrollContainer.new()
	place(p,scroll,31,92,637,630)
	scroll.mouse_filter = MOUSE_FILTER_STOP
	scroll.add_child(_table)
	_switch(_id)

## Apply the selected ID and rebuild the scrollable rows with their exact LTRB values.
func _switch(id: String) -> void:
	if not engine.apply_theme_to_tree(_area,id):
		return
	_id = id
	_pick(_key)
	clear_children(_table)
	for stem in engine.specs[id]:
		var row := Control.new()
		_table.add_child(row)
		row.custom_minimum_size = Vector2(610,41)
		caption(row,stem,2,0,369,CREAM)
		for side in 4:
			caption(row,str(engine.specs[id][stem].margins[side]),410+side*52,0,51,GOLD)
	for i in 4:
		var state: String = ["normal","hover","pressed","disabled"][i]
		var style := engine.style("button_gold_"+state,id)
		if style:
			_samples[i].add_theme_stylebox_override("normal",style)

## Swap just the preview style. The outer sample dimensions do not change.
func _pick(stem: String) -> void:
	_key = stem
	var style := engine.style(stem,_id)
	if style:
		_preview.add_theme_stylebox_override("panel",style)
	_resize(_preview.size.x,0)

## Change one dimension at a time and recenter to keep opposite corners visible.
func _resize(value: float, axis: int) -> void:
	if axis == 2:
		_bar.value = value
		return
	_preview.size[axis] = value
	_preview.position = (Vector2(530,250)-_preview.size*0.5).round()
	_size_label.text = "%d × %d px" % [_preview.size.x,_preview.size.y]
