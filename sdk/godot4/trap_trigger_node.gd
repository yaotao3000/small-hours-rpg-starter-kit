# Small Hours Universal Game Asset SDK v2.1.0 (MIT) · Catalog & Docs: https://small-hours-assets.vercel.app/
class_name TrapTriggerNode
extends Node
## Attach one helper per stage. State is logical and remains useful on static props.

## Current logical state after a valid input, independent of animation length.
signal state_changed(state: String)
var state := "closed"
var _kind := "chest"
var _stage: SmallHoursStage3D

## Bind a loaded stage as chest, spikes or lever. Spikes begin armed.
func configure(stage: SmallHoursStage3D, kind: String) -> void:
	_stage = stage
	_kind = kind
	state = "armed" if kind == "spikes" else "closed"
	_stage.play_semantic("arm" if kind == "spikes" else "close")

## Toggle chest/lever, or alternate strike and rearm. Return the resulting state.
func trigger() -> String:
	if not is_instance_valid(_stage):
		return state
	# The strike clip may retract automatically. The spent latch still requires
	# rearming so the gameplay damage window cannot repeat on every frame.
	if _kind == "spikes":
		state = "fired" if state == "armed" else "armed"
		_stage.play_semantic("fire" if state == "fired" else "arm")
	else:
		state = "open" if state == "closed" else "closed"
		_stage.play_semantic(state)
	state_changed.emit(state)
	return state
