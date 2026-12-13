extends Control
## Free Lite demo: a stacking, weight-limited inventory in about 60 lines.
##
##   1 add wood   2 add iron ore   3 add health potions   4 add a sword
##   R remove 5 wood   S sort   X clear

var registry := KlvItemRegistry.new()
var bag: KlvInventory
var _label: Label


func _ready() -> void:
	_item("wood", "Timber", "resource", 99, 0.5)
	_item("iron_ore", "Iron Ore", "resource", 50, 1.2)
	_item("health_potion", "Health Potion", "consumable", 10, 0.4)
	_item("iron_sword", "Iron Sword", "weapon", 1, 3.0)
	bag = KlvInventory.new(registry, 12, 80.0)
	var back := ColorRect.new()
	back.color = Color("#070a14")
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	_label = Label.new()
	_label.position = Vector2(32, 24)
	_label.add_theme_font_size_override("font_size", 20)
	add_child(_label)
	bag.changed.connect(_show)
	bag.add_item("wood", 120)
	bag.add_item("iron_ore", 8)
	_show()


func _item(id: String, item_name: String, category: String, stack: int, weight: float) -> void:
	registry.register(KlvItem.make(id, item_name, category, stack, weight))


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed:
		return
	match key.keycode:
		KEY_1: bag.add_item("wood", 20)
		KEY_2: bag.add_item("iron_ore", 10)
		KEY_3: bag.add_item("health_potion", 4)
		KEY_4: bag.add_item("iron_sword", 1)
		KEY_R: bag.remove_item("wood", 5)
		KEY_S: bag.sort_items()
		KEY_X: bag.clear()


func _show() -> void:
	var lines: Array[String] = ["KLV INVENTORY (Lite)    weight %.1f / %.0f kg    free slots %d" % [bag.total_weight(), bag.max_weight, bag.free_slots()], ""]
	for index in bag.slot_count():
		if bag.is_slot_empty(index):
			lines.append("%2d  -" % (index + 1))
		else:
			lines.append("%2d  %s x%d" % [index + 1, registry.name_of(bag.slot_item_id(index)), bag.slot_amount(index)])
	lines.append("")
	lines.append("Keys: 1 wood  2 ore  3 potions  4 sword  R remove 5 wood  S sort  X clear")
	_label.text = "\n".join(lines)
