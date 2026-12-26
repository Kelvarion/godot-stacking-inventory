## One kind of item. Plain data, no scene needed.
##
##     var sword := KlvItem.make("iron_sword", "Iron Sword", "weapon", 1, 3.0)
##     sword.equip_slot = "weapon"
##     sword.modifiers = {"attack": 6.0}
class_name KlvItem
extends RefCounted

## Stable key used in save files. Never rename it after you ship.
var id := ""
var display_name := ""
var category := "resource"
var max_stack := 99
## Weight of ONE item. 0 means weightless.
var weight := 0.0
## Name of the equipment slot this item fits ("" when it cannot be worn).
var equip_slot := ""
## Stat bonuses while worn, for example {"attack": 6.0, "defense": 2.0}.
var modifiers := {}
var color := Color.WHITE
## Optional picture for the panels. Without one they draw a colored tile with two letters. Not part of to_dict().
var icon: Texture2D
var description := ""
## Shop value. The kit never uses it; it is there for your own code.
var value := 0


static func make(p_id: String, p_name: String, p_category := "resource", p_max_stack := 99, p_weight := 0.0) -> KlvItem:
	var item := KlvItem.new()
	item.id = p_id
	item.display_name = p_name
	item.category = p_category
	item.max_stack = maxi(1, p_max_stack)
	item.weight = maxf(0.0, p_weight)
	return item


func is_equipment() -> bool:
	return equip_slot != ""


## "+6 attack, +2 defense" for tooltips.
func modifier_text() -> String:
	var parts: Array[String] = []
	var stats := modifiers.keys()
	stats.sort()
	for stat in stats:
		var amount := float(modifiers[stat])
		parts.append("%s%s %s" % ["+" if amount >= 0.0 else "", _number(amount), stat])
	return ", ".join(parts)


func to_dict() -> Dictionary:
	return {
		"id": id, "name": display_name, "category": category, "max_stack": max_stack,
		"weight": weight, "equip_slot": equip_slot, "modifiers": modifiers.duplicate(),
		"color": color.to_html(false), "description": description, "value": value,
	}


static func from_dict(data: Dictionary) -> KlvItem:
	var item := KlvItem.make(str(data.get("id", "")), str(data.get("name", "")), str(data.get("category", "resource")), int(data.get("max_stack", 99)), float(data.get("weight", 0.0)))
	item.equip_slot = str(data.get("equip_slot", ""))
	var mods = data.get("modifiers", {})
	if mods is Dictionary:
		for stat in mods:
			item.modifiers[str(stat)] = float(mods[stat])
	item.color = Color.html(str(data.get("color", "ffffff")))
	item.description = str(data.get("description", ""))
	item.value = int(data.get("value", 0))
	return item


static func _number(amount: float) -> String:
	return str(int(amount)) if is_equal_approx(amount, roundf(amount)) else "%.1f" % amount
