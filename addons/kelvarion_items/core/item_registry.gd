## Every item your game knows about, looked up by id.
class_name KlvItemRegistry
extends RefCounted

var _items := {}
var _order: Array[String] = []


## Adds an item, or replaces the one with the same id.
func register(item: KlvItem) -> KlvItem:
	if not _items.has(item.id):
		_order.append(item.id)
	_items[item.id] = item
	return item


func get_item(id: String) -> KlvItem:
	return _items.get(id)


func knows(id: String) -> bool:
	return _items.has(id)


func size() -> int:
	return _items.size()


## Ids in the order they were registered.
func ids() -> Array[String]:
	return _order.duplicate()


func in_category(category: String) -> Array[KlvItem]:
	var found: Array[KlvItem] = []
	for id in _order:
		var item: KlvItem = _items[id]
		if item.category == category:
			found.append(item)
	return found


func name_of(id: String) -> String:
	var item: KlvItem = _items.get(id)
	return item.display_name if item != null else id


func to_dict() -> Dictionary:
	var list: Array = []
	for id in _order:
		list.append((_items[id] as KlvItem).to_dict())
	return {"items": list}


static func from_dict(data: Dictionary) -> KlvItemRegistry:
	var registry := KlvItemRegistry.new()
	var list = data.get("items", [])
	if list is Array:
		for entry in list:
			if entry is Dictionary:
				registry.register(KlvItem.from_dict(entry))
	return registry
