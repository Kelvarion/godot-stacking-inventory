extends Control
## Free Lite demo: a stacking, weight-limited inventory with a small screen of its own.
##
##   1 add wood   2 add iron ore   3 add health potions   4 add a sword
##   R remove 5 wood   S sort   X clear

var registry := KlvItemRegistry.new()
var bag: KlvInventory
var _label: Label

const Look := preload("res://demo/look.gd")
const Icons := preload("res://demo/icons.gd")
const AT := Vector2(68, 96)


func _ready() -> void:
	_item("wood", "Timber", "resource", 99, 0.5)
	_item("iron_ore", "Iron Ore", "resource", 50, 1.2)
	_item("health_potion", "Health Potion", "consumable", 10, 0.4)
	_item("iron_sword", "Iron Sword", "weapon", 1, 3.0)
	bag = KlvInventory.new(registry, 12, 80.0)
	theme = Look.make()
	_label = Label.new()
	_label.position = Vector2(72, 30)
	_label.add_theme_font_size_override("font_size", 34)
	_label.add_theme_color_override("font_color", Look.PAPER)
	add_child(_label)
	var keys := Label.new()
	keys.text = "1 wood    2 ore    3 potions    4 sword    R remove 5 wood    S sort    X clear"
	keys.position = Vector2(72, 640)
	keys.add_theme_font_size_override("font_size", 26)
	keys.add_theme_color_override("font_color", Look.PAPER)
	add_child(keys)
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
	_label.text = "%.1f / %.0f kg      %d of %d slots free" % [bag.total_weight(), bag.max_weight, bag.free_slots(), bag.slot_count()]
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#6a3b3a"))
	draw_rect(Rect2(0, 0, size.x, 10), Color("#8f5444"))
	draw_rect(Rect2(AT - Vector2(16, 16), Vector2(1160, 538)), Color("#8f5444"))
	for index in bag.slot_count():
		var cell := Vector2(index % 4, floori(index / 4.0))
		var rect := Rect2(AT + cell * Vector2(286, 174), Vector2(270, 158))
		draw_rect(rect, Color("#3f2631"))
		draw_rect(rect.grow(-4), Color("#dcae83") if not bag.is_slot_empty(index) else Color("#b98a68"))
		if bag.is_slot_empty(index):
			continue
		var id := bag.slot_item_id(index)
		draw_texture_rect(Icons.of(id), Rect2(rect.position + Vector2(12, 31), Vector2(96, 96)), false)
		draw_string(Look.FONT, rect.position + Vector2(118, 70), "x%d" % bag.slot_amount(index), HORIZONTAL_ALIGNMENT_LEFT, -1, 56, Look.INK)
		draw_string(Look.FONT, rect.position + Vector2(118, 106), registry.name_of(id), HORIZONTAL_ALIGNMENT_LEFT, 150, 25, Look.INK)
