# Small Hours Universal Game Asset SDK v2.2.0 (MIT) · Catalog & Docs: https://small-hours-assets.vercel.app/
class_name SmallHoursDialogueQuest
extends RefCounted
## A graph consists of named lines, choices and optional quests. Connect signals
## before calling start. No scene dependencies, so the same graph works in tests.

## Current line ID, localized display text and the currently unlocked choice labels.
signal dialogue_line_shown(id: String, text: String, labels: PackedStringArray)
## The previous line ID and zero-based index in the displayed choices.
signal choice_selected(id: String, index: int)
## A quest entered the active journal.
signal quest_started(id: String)
## Journal progress after a transition, either active or completed.
signal quest_updated(id: String, state: String)
## Emitted once per quest after its inventory rewards have been delivered.
signal quest_completed(id: String)

var inventory: SmallHoursInventoryModel
var flags := {}
var quests := {}
var current := ""
var _graph := {}
var _choices: Array = []
var _busy := false

## Pass the player's inventory to share quest rewards. Otherwise create an isolated bag.
func _init(bag: SmallHoursInventoryModel = null) -> void:
	inventory = bag if bag else SmallHoursInventoryModel.new()

## Reject broken edges, unknown quest IDs and invalid reward amounts before play.
## A successful load starts a fresh journal and preserves the attached inventory.
func load_graph(path: String) -> bool:
	if not FileAccess.file_exists(path) or _busy:
		return false
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not data.get("nodes") is Dictionary or not data.nodes.has(data.get("start")):
		return false
	var rewards: Variant = data.get("quests",{})
	if not rewards is Dictionary:
		return false
	for id in rewards:
		var reward: Variant = rewards[id]
		if not reward is Dictionary or not SmallHoursInventoryModel._number(reward.get("gold",0)) or not reward.get("items",{}) is Dictionary:
			return false
		for item in reward.get("items",{}):
			if not SmallHoursInventoryModel._number(reward.items[item]) or reward.items[item] < 1 or item.is_empty():
				return false
	# Validate edges only after the whole node table is available, so forward
	# references and deliberate loops are legal without recursive graph traversal.
	for id in data.nodes:
		var line: Variant = data.nodes[id]
		if not line is Dictionary or not line.get("text") is String or not line.get("choices",[]) is Array:
			return false
		for edge in line.get("choices",[]):
			if not edge is Dictionary or not edge.get("label") is String or not data.nodes.has(edge.get("next")):
				return false
			for field in ["requires","set","accept","complete"]:
				if not edge.get(field,"") is String:
					return false
			if edge.has("accept") and edge.has("complete"):
				return false
			for key in ["accept","complete"]:
				if edge.has(key) and not rewards.has(edge[key]):
					return false
	_graph = data
	flags.clear()
	quests.clear()
	_choices.clear()
	current = ""
	return true

## Begin or revisit the entry line. Existing rewards and flags survive revisits.
func start() -> bool:
	if _graph.is_empty() or _busy:
		return false
	_show(_graph.start)
	return true

## Cache visible edges so UI indices remain stable even with locked choices.
func _show(id: String) -> void:
	current = id
	var line: Dictionary = _graph.nodes[id]
	var labels := PackedStringArray()
	_choices.clear()
	for edge in line.get("choices",[]):
		if edge.has("requires") and not flags.get(edge.requires,false):
			continue
		if edge.has("accept") and quests.has(edge.accept):
			continue
		if edge.has("complete") and quests.get(edge.complete) != "active":
			continue
		_choices.append(edge)
		labels.append(edge.label)
	dialogue_line_shown.emit(id,line.text,labels)

## Resolve a displayed index. Reject reentrant clicks and check reward capacity
## before committing so a full wallet cannot lose the player's quest.
func choose(index: int) -> bool:
	if _busy or index < 0 or index >= _choices.size():
		return false
	var edge: Dictionary = _choices[index]
	if edge.has("requires") and not flags.get(edge.requires,false):
		return false
	var reward := {}
	if edge.has("complete"):
		reward = _graph.quests[edge.complete]
		if inventory.gold + int(reward.get("gold",0)) > SmallHoursInventoryModel.LIMIT:
			return false
		for item in reward.get("items",{}):
			if not inventory.can_add(item,int(reward.items[item])):
				return false
	# Synchronous UI listeners may immediately call choose again. Lock until the
	# new line and visible indices are committed to avoid paying the same edge twice.
	_busy = true
	choice_selected.emit(current,index)
	if edge.has("set"):
		flags[edge.set] = true
	if edge.has("accept"):
		quests[edge.accept] = "active"
		quest_started.emit(edge.accept)
		quest_updated.emit(edge.accept,"active")
	if edge.has("complete"):
		quests[edge.complete] = "completed"
		inventory.change_gold(int(reward.get("gold",0)))
		for item in reward.get("items",{}):
			inventory.add_item(item,int(reward.items[item]))
		quest_updated.emit(edge.complete,"completed")
		quest_completed.emit(edge.complete)
	_show(edge.next)
	_busy = false
	return true
