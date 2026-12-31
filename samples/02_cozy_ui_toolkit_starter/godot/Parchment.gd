extends Control

const Art = preload("res://Art.gd")
const LINES := [
	"The lanterns are lit! Shall we take the long way home?",
	"Follow the gold lights past the tea shop.",
	"One last stop for warm chestnuts?"
]
var page := 0
var speech: Label
var prompt: Label

func panel(fill: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(4)
	style.set_corner_radius_all(14)
	style.shadow_color = Color("1c152b99")
	style.shadow_offset = Vector2(0,6)
	style.shadow_size = 2
	return style

func label_at(x: int, y: int, text: String, pixels: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = Vector2(x,y)
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color",color)
	add_child(label)
	return label

func image_at(id: String, rect: Rect2) -> void:
	var picture := TextureRect.new()
	picture.texture = Art.texture(id)
	picture.position = rect.position
	picture.size = rect.size
	add_child(picture)

func _ready() -> void:
	theme = Theme.new()
	theme.set_stylebox("panel", "Panel", panel(Color("ffe8b6"),Color("ac6040")))
	theme.set_type_variation("Hud", "Panel")
	theme.set_stylebox("panel", "Hud", panel(Color("301f3c"),Color("f4b45d")))
	image_at("Festival",Rect2(0,0,1280,720))
	var hud := Panel.new()
	hud.theme_type_variation = "Hud"
	hud.position = Vector2(38,34)
	hud.size = Vector2(313,78)
	add_child(hud)
	for i in range(3):
		image_at("Heart",Rect2(60+i*49,54,44,40))
	label_at(224,53,"125 G",26,Color("ffda79"))
	var paper := Panel.new()
	paper.position = Vector2(70,454)
	paper.size = Vector2(1140,212)
	add_child(paper)
	image_at("Pip",Rect2(96,472,176,176))
	label_at(304,484,"PIP   /   LANTERN KEEPER",22,Color("9f4936"))
	speech = label_at(304,534,LINES[0],28,Color("422739"))
	prompt = label_at(909,605,"",21,Color("9f4936"))
	show_page()

func show_page() -> void:
	speech.text = LINES[page]
	prompt.text = "%02d / 03      Click to continue  ›" % (page+1)

func _input(event: InputEvent) -> void:
	var click: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT
	var next: bool = event is InputEventKey and event.keycode == KEY_SPACE
	if (click or next) and event.is_pressed() and not event.is_echo():
		page = (page+1) % LINES.size()
		show_page()
