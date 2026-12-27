extends "res://widgets.gd"
## Playable tavern. The legacy screen layout delegates stack and quest transitions to the SDK.

const ITEMS := preload("res://items.gd").BAG
const RARITY := {"Common":"f3d5ab","Fine":"83e4ae","Rare":"8ecbff","Arcane":"d8a3ff","Legendary":"ffca55"}
const GREETING := "Come in, Rowan! There’s stew on the fire and a letter for you by the hearth."

var hp := 62
var mp := 48
var xp := 340
var level := 8
var coins := 128
var checked := [true, false, false]
var accepted := false
var selected := 4
var equipped := -1
var bag := SmallHoursInventoryModel.new()
var story := SmallHoursDialogueQuest.new(bag)
var counts: Array[int] = []
var bars: Array[Control] = []
var numbers: Array[Label] = []
var meter_tweens: Array[Tween] = []
var slot_frames: Array[TextureRect] = []
var slot_counts: Array[Label] = []
var slot_icons: Array[TextureRect] = []
var over := -1
var quests: Array[Label] = []
var objectives: Array[Label] = []
var checks: Array[TextureRect] = []
var tally: Label
var coin_label: Label
var class_label: Label
var rank_label: Label
var item_name: Label
var rarity: Label
var stat: Label
var flavor: Label
var item_icon: TextureRect
var use_button: Button
var speech: Label
var shop: Button
var accept: Button
var rest: Button
var toast: Label
var toast_tween: Tween
var shopping := false

## Seed the visible bag, construct controls, then emit the opening line once labels exist.
func _ready() -> void:
	$Tavern.add_child(preload("res://embers.gd").new())
	# Keep the legacy display order while using ID-based stacks for purchases and rewards.
	bag.change_gold(coins)
	for entry in ITEMS:
		var definition := {}
		if entry[5] == "Equip":
			definition.slot = "ring" if entry[0] == "ring" else ("shield" if entry[0] == "shield" else "weapon")
			definition[entry[3].get_slice(" ",1).to_lower()] = entry[6]
		elif entry[5] != "Inspect":
			if "HP" in entry[3]: definition.hp = entry[6]
			if "MP" in entry[3]: definition.mp = entry[6]
		bag.add_item(entry[0],entry[7],definition)
		counts.append(entry[7])
	story.load_graph("res://examples/godot4/01_cozy_rpg_hud_and_inventory/inn.json")
	build_hud()
	build_bag()
	build_inspector()
	build_journal()
	build_dialogue()
	story.dialogue_line_shown.connect(_line)
	story.start()
	toast = words(self,"",692,662,690,62,32,CREAM,TITLE,true,9)
	update_all(false)

## Render the spoken line. V1 keeps its shop and journal buttons in fixed positions.
func _line(_id: String, text: String, _choices: PackedStringArray) -> void:
	speech.text = text

## Build three clipped meters. The clipping parent preserves the rounded end of a short fill.
func build_hud() -> void:
	var p := $Hero
	box(p,"hud_panel",0,0,p.size.x,p.size.y)
	portrait(p,"rowan",15,21,177)
	box(p,"speaker_nameplate",39,161,129,44,35,14,false)
	rank_label = words(p,"",47,159,113,44,19,CREAM,UI,true)
	words(p,"Rowan",202,17,152,39,34,GOLD,TITLE)
	class_label = words(p,"Woodland Ranger",341,20,188,36,20,CREAM,BODY,true)
	for i in 3:
		var y := 60+i*34
		var k: String = ["hp","mp","xp"][i]
		box(p,"bar_empty",218,y,304,28,16,7,false)
		# Clip the two 10 px end slices when the value drops below 20 px.
		var meter := Control.new()
		meter.clip_contents = true
		place(p,meter,224,y+6,26,16)
		var fill := box(meter,"bar_"+k+"_fill",0,0,26,16,10,5,false)
		fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bars.append(meter)
		pic(p,"bar_"+k+"_endcap",500,y-2,32,32)
		pic(p,"mark_"+k,190,y-6,40,40)
		numbers.append(words(p,"",234,y-1,252,29,16,"fff9e6",UI,true,5))
		meter_tweens.append(null)
	button(p,"− Damage",188,163,122,40,change.bind(-20,-10,0),false,17)
	button(p,"+ Heal",314,163,101,40,change.bind(20,10,0),false,17)
	button(p,"+ XP",419,163,103,40,change.bind(0,0,80),true,17)

## Create a four-column grid with one keyboard and pointer target per item.
func build_bag() -> void:
	var p := $Inventory
	box(p,"inventory_panel",0,0,p.size.x,p.size.y)
	icon(p,"chest",35,25,46)
	words(p,"Inventory",93,21,205,53,38,GOLD,TITLE)
	icon(p,"gold_coin_pouch",309,30,36)
	coin_label = words(p,"",350,24,76,49,22,GOLD,UI)
	rule(p,32,78,384,"b87840")
	for i in ITEMS.size():
		var x := 36 + (i%4)*96
		var y := 92 + floori(i/4.0)*94
		var target := hit(p,x,y,88,88,select.bind(i))
		target.tooltip_text = ITEMS[i][1] + "  ·  " + ITEMS[i][3]
		target.mouse_entered.connect(hover.bind(i))
		target.mouse_exited.connect(leave.bind(i))
		slot_frames.append(pic(target,"slot_normal",0,0,88,88))
		slot_icons.append(icon(target,ITEMS[i][0],12,12,64))
		slot_counts.append(words(target,"",52,55,32,28,19,"fff4cc",UI,true,6))

## Allocate the item detail labels once. Selection updates their text in place.
func build_inspector() -> void:
	var p := $Inspector
	box(p,"tooltip",0,0,p.size.x,p.size.y)
	item_icon = pic(p,"",30,32,64,64)
	item_name = words(p,"",104,29,195,41,31,GOLD,TITLE)
	rarity = words(p,"",105,68,188,23,17,CREAM,UI)
	rule(p,34,107,256,"a16745")
	stat = words(p,"",26,114,272,34,21,"a0efbc",UI,true)
	flavor = words(p,"",23,151,278,63,21,"efd9bf",BODY,true)
	use_button = button(p,"Drink",44,224,236,52,use_item,true,24)

## Bind each row index explicitly so toggling a checkbox updates only that objective.
func build_journal() -> void:
	var p := $Journal
	box(p,"quest_tracker",0,0,p.size.x,p.size.y)
	box(p,"walnut_header",-3,-2,478,79,32,32,false)
	icon(p,"scroll",36,11,53)
	words(p,"Quest Log",100,7,211,57,38,GOLD,TITLE)
	tally = words(p,"",351,9,93,52,22,CREAM,UI,true)
	for i in 3:
		var y := 83+79*i
		var target := hit(p,32,y,408,77,toggle_quest.bind(i))
		checks.append(pic(target,"checkbox_off",5,18,40,40))
		quests.append(words(target,"",62,3,345,38,28,INK,TITLE))
		objectives.append(words(target,"",62,39,345,30,20,"663820",BODY))
		if i<2: rule(p,45,y+77,382,"bb8247")

## Place the innkeeper and shared buttons. Trading reuses the same three hit targets.
func build_dialogue() -> void:
	var p := $Dialogue
	box(p,"dialogue_box",0,0,p.size.x,p.size.y)
	portrait(p,"bram",38,19,208)
	box(p,"speaker_nameplate",255,-23,355,62,35,14)
	words(p,"Bram  ·  Innkeeper",271,-24,323,61,30,CREAM,TITLE,true)
	speech = words(p,GREETING,274,42,1094,88,29,INK)
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule(p,273,132,1084,"bf8243")
	shop = button(p,"Browse Wares",270,151,344,62,browse,false,25,"gold_coin_pouch")
	accept = button(p,"Accept Quest",637,151,354,62,accept_quest,true,25,"scroll")
	rest = button(p,"Rest at Hearth",1014,151,344,62,rest_or_back,false,25,"campfire")

## Apply signed health, mana and experience deltas, then convert excess XP to a new level.
func change(health: int, mana: int, experience: int) -> void:
	# One active equipment slot. Guard absorbs damage, magic protects MP,
	# and attack raises the XP gained in training.
	if equipped >= 0:
		var perk: String = ITEMS[equipped][3]
		var bonus: int = ITEMS[equipped][6]
		if health<0 and "Guard" in perk: health = mini(0,health+bonus)
		if mana<0 and "Magic" in perk: mana = mini(0,mana+bonus)
		if experience>0 and "Attack" in perk: experience += bonus
	hp = clampi(hp+health,0,100)
	mp = clampi(mp+mana,0,80)
	xp += experience
	if xp >= 500:
		level += 1
		xp -= 500
		notify("Level up!   ·   Level %d" % level)
	update_all()

## Refresh numbers and bars. Disable animate for the initial paint to avoid an empty first frame.
func update_all(animate := true) -> void:
	rank_label.text = "Lv. %d" % level
	coin_label.text = str(coins)
	for i in 3:
		var current: int = [hp,mp,xp][i]
		var maximum: int = [100,80,500][i]
		numbers[i].text = "%s   %d / %d" % [["HP","MP","XP"][i],current,maximum]
		var amount := 292.0 * current / maximum
		var bar := bars[i]
		bar.visible = current > 0
		if meter_tweens[i]: meter_tweens[i].kill()
		if animate and not is_equal_approx(bar.size.x,amount):
			meter_tweens[i] = create_tween()
			meter_tweens[i].tween_property(bar,"size:x",amount,0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			bar.size.x = amount
	refresh_slots()
	inspect()
	refresh_quests()

## Remember the pointer index i, with -1 meaning the pointer is outside the grid.
func hover(i: int) -> void:
	over = i
	refresh_slots()

## Clear i only if it is still hovered. Adjacent targets can receive events in the same frame.
func leave(i: int) -> void:
	if over == i: hover(-1)

## Paint selection above hover and rarity. A zero-count item remains visible for restocking.
func refresh_slots() -> void:
	class_label.text = "Woodland Ranger" if equipped < 0 else ITEMS[equipped][3]
	for i in ITEMS.size():
		var kind := "normal"
		if ITEMS[i][2] == "Arcane": kind = "rarity_arcane"
		if ITEMS[i][2] == "Legendary": kind = "rarity_gold"
		if over == i: kind = "hover"
		if selected == i: kind = "selected"
		slot_frames[i].texture = texture("slot_" + kind)
		slot_icons[i].modulate = Color.WHITE if counts[i]>0 else Color(1,1,1,0.25)
		slot_counts[i].text = str(counts[i]) if ITEMS[i][7]>1 or counts[i]==0 else ""
		if equipped==i: slot_counts[i].text = "E"

## Change the active row to i and refresh both slot and inspector views.
func select(i: int) -> void:
	selected = i
	refresh_slots()
	inspect()

## Read the selected definition, show its action and prevent spending an empty stack.
func inspect() -> void:
	var item: Array = ITEMS[selected]
	item_icon.texture = texture("icons_64x64/" + item[0])
	item_name.text = item[1]
	rarity.text = item[2].to_upper()
	rarity.add_theme_color_override("font_color",Color(RARITY[item[2]]))
	stat.text = item[3]
	flavor.text = item[4]
	use_button.text = "Unequip" if equipped==selected else item[5]
	if counts[selected]==0: use_button.text = "Used up"
	use_button.disabled = counts[selected]==0

## Apply the selected action. Report actual recovered HP and MP after caps.
func use_item() -> void:
	var item: Array = ITEMS[selected]
	if counts[selected] == 0: return
	if item[5] == "Equip":
		# This screen exposes one active perk. The model also supports six simultaneous slots.
		if equipped >= 0:
			bag.unequip(bag.definitions[ITEMS[equipped][0]].slot)
		equipped = -1 if equipped==selected else selected
		if equipped >= 0:
			bag.equip(item[0])
		notify(("Equipped  ·  " if equipped>=0 else "Removed  ·  ") + item[1])
	elif item[5] == "Inspect":
		notify(item[1] + "  ·  " + item[3])
	else:
		var old_hp := hp
		var old_mp := mp
		bag.hp = hp
		bag.mp = mp
		if not bag.use_item(item[0]):
			notify("Already full")
			return
		counts[selected] = bag.counts[item[0]]
		change(bag.hp-hp,bag.mp-mp,0)
		var result := "+%d HP" % (hp-old_hp) if hp>old_hp else ""
		if mp>old_mp: result += "  +%d MP" % (mp-old_mp)
		notify(result)
	refresh_slots()
	inspect()

## Rebuild journal text from acceptance and completion bits without recreating nodes.
func refresh_quests() -> void:
	var titles := ["A Warm Welcome", "The Last Lantern" if accepted else "A Letter for Rowan", "Gather Sweetleaf"]
	var tasks := ["Find the Lantern Inn", "Light the mill keeper’s lamp" if accepted else "Speak with Bram", "Pick herbs along the river"]
	tally.text = "%d / 3" % checked.count(true)
	for i in 3:
		checks[i].texture = texture("checkbox_on" if checked[i] else "checkbox_off")
		quests[i].text = titles[i]
		quests[i].add_theme_color_override("font_color",Color("275137" if checked[i] else INK))
		objectives[i].text = "Completed" if checked[i] else tasks[i]

## Toggle journal index i. The story graph gates the one-time mill reward.
func toggle_quest(i: int) -> void:
	checked[i] = not checked[i]
	if i == 1 and accepted and checked[i] and story.current == "mill":
		# Completing this entry twice must never duplicate the reward.
		story.choose(0)
		coins = bag.gold
		counts[4] = bag.counts.hp_vial
		coin_label.text = str(coins)
		refresh_slots()
		inspect()
	refresh_quests()
	notify(("Completed  ·  " if checked[i] else "Tracking  ·  ") + quests[i].text)
	checks[i].pivot_offset = Vector2(20,20)
	checks[i].scale = Vector2(1.32,1.32)
	create_tween().tween_property(checks[i],"scale",Vector2.ONE,0.26).set_trans(Tween.TRANS_BACK)

## Enter trading mode, or buy a ruby potion if already browsing.
func browse() -> void:
	if shopping:
		purchase(4,12)
		return
	shopping = true
	speech.text = "Fresh from the still! Ruby for a weary body, azure for a tired mind. Which will it be?"
	shop.text = "Ruby Vial  ·  12 g"
	shop.icon = texture("icons_64x64/hp_vial")
	accept.text = "Azure Vial  ·  10 g"
	accept.icon = texture("icons_64x64/mp_vial")
	rest.text = "Back"
	rest.icon = texture("back")

## Spend price gold on item index i only when the current balance can cover it.
func purchase(i: int, price: int) -> void:
	if price > coins:
		speech.text = "Keep those last coins for the road, friend. No charge for a seat by the fire."
		return
	bag.change_gold(-price)
	bag.add_item(ITEMS[i][0])
	coins = bag.gold
	counts[i] = bag.counts[ITEMS[i][0]]
	coin_label.text = str(coins)
	select(i)
	speech.text = "One %s for the road. Keep it tucked safely in your satchel!" % ITEMS[i][1]

## Accept the letter, request a reminder or buy mana depending on the visible choice.
func accept_quest() -> void:
	if shopping:
		purchase(5,10)
	elif accepted:
		speech.text = "The mill keeper sends his thanks. You’ve earned a place by this fire." if checked[1] else "Past the bridge, follow the fireflies. They’ll lead you straight to the mill."
	else:
		accepted = true
		checked[1] = false
		refresh_quests()
		accept.text = "Ask About Mill"
		rest.text = "Rest at Hearth"
		story.start()
		story.choose(0)
		notify("New quest  ·  The Last Lantern")

## Close the shop without healing, or restore both vitals at the hearth.
func rest_or_back() -> void:
	if shopping:
		shopping = false
		shop.text = "Browse Wares"
		shop.icon = texture("icons_64x64/gold_coin_pouch")
		accept.text = "Ask About Mill" if accepted else "Accept Quest"
		accept.icon = texture("icons_64x64/scroll")
		rest.text = "Rest at Hearth"
		rest.icon = texture("icons_64x64/campfire")
		speech.text = "Safe travels, Rowan. The mill is just beyond the bridge." if accepted else GREETING
	else:
		change(100,80,0)
		if not accepted:
			story.start()
			story.choose(1)
		else:
			speech.text = "The path will still be there tomorrow. Rest awhile."
		notify("Fully rested  ·  HP & MP restored")

## Show note above the dialogue. Cancel an older tween so it cannot hide the new message.
func notify(note: String) -> void:
	if toast_tween: toast_tween.kill()
	toast.text = note
	toast.modulate.a = 1.0
	toast.position.y = 667
	toast_tween = create_tween()
	toast_tween.tween_property(toast,"position:y",640.0,0.42).set_trans(Tween.TRANS_SINE)
	toast_tween.tween_interval(0.68)
	toast_tween.tween_property(toast,"modulate:a",0.0,0.33)
