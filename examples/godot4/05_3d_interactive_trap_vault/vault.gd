extends "res://examples/godot4/workbench.gd"
## Three independent viewports let both traps animate simultaneously.
var triggers: Array[TrapTriggerNode] = []
var _labels: Array[Label] = []
var _actions: Array[Button] = []
var _espresso: SmallHoursStage3D

## Resolve assets by file stem, independent of discovery order or display title.
func _ready() -> void:
	heading("Dungeon vault","C   Chest      /      S   Spikes      /      T   Trigger both traps      /      Drag inside each display to orbit")
	chip(self,"Trigger all   ·   T",1510,155,338,trigger_all,true)
	var stems := ["SH_RoyalChest_v3","SH_FloorSpikeTrap_v3","SH_EspressoMachine_v2"]
	for i in stems.size():
		var x := 72+604*i
		var scene := showroom(x,267,566,493)
		for model in SmallHoursPackRegistry.discover_models():
			if model.glb.get_file().get_basename() != stems[i]:
				continue
			scene.load_model(model.glb,model.scale)
			var p := card(self,x,781,566,232)
			words(p,model.name,24,13,520,65,34,CREAM,TITLE,true)
			_labels.append(words(p,"Static prop   ·   Chrome & enamel",20,79,526,42,21,JADE,UI,true))
			if i < 2:
				var helper := TrapTriggerNode.new()
				add_child(helper)
				triggers.append(helper)
				helper.configure(scene,"chest" if i == 0 else "spikes")
				_actions.append(chip(p,"",30,146,506,helper.trigger,true))
				helper.state_changed.connect(_update.bind(i))
				_update(helper.state,i)
			else:
				_espresso = scene
				chip(p,"Reset espresso camera",30,146,506,_espresso.reset_camera)
			break

## Bind both keyboard and pointer paths to the same state machine.
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_C: triggers[0].trigger()
			KEY_S: triggers[1].trigger()
			KEY_T: trigger_all()

## Advance both loaded traps once. The espresso machine has no animation track.
func trigger_all() -> void:
	for helper in triggers:
		helper.trigger()

## Show current state separately from the action the next click will perform.
func _update(state: String, i: int) -> void:
	_labels[i].text = "State   ·   " + state.capitalize()
	_actions[i].text = {"closed":"Open chest   ·   C","open":"Close chest   ·   C",
		"armed":"Fire spikes   ·   S","fired":"Arm spikes   ·   S"}[state]
