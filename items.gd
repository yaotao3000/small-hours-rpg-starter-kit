extends RefCounted
## Starter item definitions in display order. IDs are stable across art upgrades.

# Icon stem, name, rarity, stat text, story, action, potency, count.
const BAG := [
	["sword", "Dawnblade", "Rare", "+12 Attack", "Its edge catches the sun\nbefore the hills do.", "Equip", 12, 1],
	["shield", "Sunward", "Rare", "+8 Guard", "Old brass, polished by\na hundred journeys.", "Equip", 8, 1],
	["bow", "Yew Bow", "Fine", "+10 Attack", "The string hums like a hive\nin the summer heat.", "Equip", 10, 1],
	["staff", "Frostbloom", "Arcane", "+16 Magic", "A shard of winter, cool\neven beside the hearth.", "Equip", 16, 1],
	["hp_vial", "Ruby Vial", "Fine", "Restores 30 HP", "Brewed from wild berries\nand a little hearthfire.", "Drink", 30, 3],
	["mp_vial", "Azure Vial", "Fine", "Restores 25 MP", "Moonlight steeped in dew\nfrom the abbey garden.", "Drink", 25, 2],
	["elixir", "Star Elixir", "Arcane", "Restores 50 HP & MP", "A whole night sky in\none small bottle.", "Drink", 50, 1],
	["bread", "Hearth Loaf", "Common", "Restores 12 HP", "Still warm. Someone saved\nyou the crusty end.", "Eat", 12, 4],
	["apple", "Hill Apple", "Common", "Restores 8 HP", "Tart enough to wake\na sleeping troll.", "Eat", 8, 5],
	["herb", "Sweetleaf", "Fine", "Restores 10 MP", "A sprig under your pillow\nkeeps bad dreams away.", "Eat", 10, 3],
	["ring", "Briar Ring", "Legendary", "+5 Guard", "The gold band sprouts\na new leaf each spring.", "Equip", 5, 1],
	["ruby", "Ember Ruby", "Rare", "Value  ·  80 gold", "A spark from the forge\nof the mountain kings.", "Inspect", 0, 1],
	["scroll", "Old Charter", "Common", "Quest item", "The wax seal bears the\nmark of a lantern.", "Inspect", 0, 1],
	["spellbook", "Night Folio", "Arcane", "+14 Magic", "The ink rearranges itself\nwhen you look away.", "Equip", 14, 1],
	["dungeon_key", "Vault Key", "Rare", "Quest item", "The lock it fits is buried\nbeneath the old mill.", "Inspect", 0, 1],
	["lantern", "Waylight", "Legendary", "+6 Magic", "A steadfast companion\non the loneliest roads.", "Equip", 6, 1],
]
