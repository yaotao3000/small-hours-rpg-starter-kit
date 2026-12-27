extends "res://examples/godot4/workbench.gd"
## Preserve the playable hearth as a standalone scene and fit its full canvas below the tabs.
func _ready() -> void:
	card(self,0,0,1920,1080,"0e181a","0e181a")
	var view := Control.new()
	place(self,view,96,108,1920,1080)
	view.scale = Vector2(0.9,0.9)
	view.add_child(preload("res://hearth.tscn").instantiate())
