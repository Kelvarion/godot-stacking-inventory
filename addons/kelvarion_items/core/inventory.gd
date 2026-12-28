## A slot-based inventory with stacking, a slot limit and a weight limit.
## No scene or UI code lives here, so it also runs on a dedicated server.
##
##     var bag := KlvInventory.new(registry, 24, 60.0)
##     var leftover := bag.add_item("iron_ore", 30)   # what did not fit
##     bag.remove_item("iron_ore", 5)                 # how many were taken
##     save["bag"] = bag.to_dict()
##
## add_item, remove_item, count_of and has_item are the four calls that
## KlvCraftingSystem, KlvEquipment and KlvLootDropper use, so those work on
## any object with the same four methods.
class_name KlvInventory
extends RefCounted

signal changed
signal item_added(item_id: String, amount: int)
signal item_removed(item_id: String, amount: int)
## Emitted when add_item() could not place everything.
signal add_failed(item_id: String, leftover: int)

const MAX_SLOTS := 1024
const _EPSILON := 0.0001

var registry: KlvItemRegistry
## 0 or less means no weight limit.
var max_weight := 0.0
var _ids: Array[String] = []
var _counts: Array[int] = []


func _init(p_registry: KlvItemRegistry = null, p_slots := 24, p_max_weight := 0.0) -> void:
	registry = p_registry if p_registry != null else KlvItemRegistry.new()
	max_weight = p_max_weight
	for slot in clampi(p_slots, 1, MAX_SLOTS):
		_ids.append("")
		_counts.append(0)


# --- reading ---------------------------------------------------------------

func slot_count() -> int:
	return _ids.size()


func slot_item_id(index: int) -> String:
	return _ids[index] if index >= 0 and index < _ids.size() else ""


func slot_amount(index: int) -> int:
	return _counts[index] if index >= 0 and index < _counts.size() else 0


func is_slot_empty(index: int) -> bool:
	return slot_amount(index) <= 0


func free_slots() -> int:
	var empty := 0
	for count in _counts:
		empty += int(count <= 0)
	return empty


func count_of(item_id: String) -> int:
	var total := 0
	for index in _ids.size():
		if _ids[index] == item_id:
			total += _counts[index]
	return total


func has_item(item_id: String, amount := 1) -> bool:
	return count_of(item_id) >= amount


func total_weight() -> float:
	var total := 0.0
	for index in _ids.size():
		if _counts[index] > 0:
			var item := registry.get_item(_ids[index])
			if item != null:
				total += item.weight * _counts[index]
	return total


## How many more of this item would fit right now (slots, stacks and weight).
func space_for(item_id: String) -> int:
	var item := registry.get_item(item_id)
	if item == null:
		return 0
	var room := 0
	for index in _ids.size():
		if _counts[index] <= 0:
			room += item.max_stack
		elif _ids[index] == item_id:
			room += item.max_stack - _counts[index]
	if max_weight > 0.0 and item.weight > 0.0:
		var by_weight := floori((max_weight - total_weight()) / item.weight + _EPSILON)
		room = mini(room, maxi(by_weight, 0))
	return room


# --- changing --------------------------------------------------------------

## Returns the leftover that did not fit (0 means everything was added).
func add_item(item_id: String, amount := 1) -> int:
	var item := registry.get_item(item_id)
	if item == null:
		if amount > 0:
			push_warning("KlvInventory.add_item: unknown item id '%s' (nothing added). Register it in the KlvItemRegistry first." % item_id)
		return maxi(amount, 0)
	if amount <= 0:
		return 0
	var to_place := mini(amount, space_for(item_id))
	var left := to_place
	for index in _ids.size():
		if left > 0 and _ids[index] == item_id and _counts[index] > 0:
			var put := mini(left, item.max_stack - _counts[index])
			_counts[index] += put
			left -= put
	for index in _ids.size():
		if left > 0 and _counts[index] <= 0:
			var put := mini(left, item.max_stack)
			_ids[index] = item_id
			_counts[index] = put
			left -= put
	if to_place > 0:
		item_added.emit(item_id, to_place)
		changed.emit()
	if to_place < amount:
		add_failed.emit(item_id, amount - to_place)
	return amount - to_place


## Returns how many were really taken. Emptier stacks are emptied first.
func remove_item(item_id: String, amount := 1) -> int:
	var left := maxi(amount, 0)
	var order: Array[int] = []
	for index in _ids.size():
		if _ids[index] == item_id and _counts[index] > 0:
			order.append(index)
	order.sort_custom(func(a: int, b: int) -> bool: return _counts[a] < _counts[b] or (_counts[a] == _counts[b] and a > b))
	for index in order:
		if left <= 0:
			break
		var take := mini(left, _counts[index])
		_counts[index] -= take
		left -= take
		if _counts[index] <= 0:
			_ids[index] = ""
	var removed := maxi(amount, 0) - left
	if removed > 0:
		item_removed.emit(item_id, removed)
		changed.emit()
	return removed


## Removes everything in one slot and returns {"id", "count"}.
func take_slot(index: int) -> Dictionary:
	var result := {"id": slot_item_id(index), "count": slot_amount(index)}
	if index >= 0 and index < _ids.size() and _counts[index] > 0:
		var item_id := _ids[index]
		var count := _counts[index]
		_ids[index] = ""
		_counts[index] = 0
		item_removed.emit(item_id, count)
		changed.emit()
	return result


## Moves a slot onto another: merges equal items up to the stack size,
## otherwise swaps. With an amount it moves only that many (a split).
func move_slot(from: int, to: int, amount := -1) -> bool:
	if from == to or from < 0 or to < 0 or from >= _ids.size() or to >= _ids.size() or _counts[from] <= 0:
		return false
	var item := registry.get_item(_ids[from])
	if item == null:
		return false
	var moving := _counts[from] if amount < 0 else mini(amount, _counts[from])
	if moving <= 0:
		return false
	if _counts[to] <= 0:
		_ids[to] = _ids[from]
		_counts[to] = moving
		_counts[from] -= moving
	elif _ids[to] == _ids[from]:
		var put := mini(moving, item.max_stack - _counts[to])
		if put <= 0:
			return false
		_counts[to] += put
		_counts[from] -= put
	elif amount < 0:
		var other_id := _ids[to]
		var other_count := _counts[to]
		_ids[to] = _ids[from]
		_counts[to] = _counts[from]
		_ids[from] = other_id
		_counts[from] = other_count
	else:
		return false
	if _counts[from] <= 0:
		_ids[from] = ""
	changed.emit()
	return true


## Splits half of a stack into the first empty slot.
func split_slot(index: int) -> bool:
	if slot_amount(index) < 2:
		return false
	for target in _ids.size():
		if _counts[target] <= 0:
			return move_slot(index, target, floori(float(slot_amount(index)) / 2.0))
	return false


## Groups by category, then name, and merges partial stacks.
func sort_items() -> void:
	var totals := {}
	for index in _ids.size():
		if _counts[index] > 0:
			totals[_ids[index]] = int(totals.get(_ids[index], 0)) + _counts[index]
	var order := totals.keys()
	order.sort_custom(func(a: String, b: String) -> bool:
		var item_a := registry.get_item(a)
		var item_b := registry.get_item(b)
		var key_a := "%s|%s" % [item_a.category if item_a != null else "~", item_a.display_name if item_a != null else a]
		var key_b := "%s|%s" % [item_b.category if item_b != null else "~", item_b.display_name if item_b != null else b]
		return key_a < key_b)
	for index in _ids.size():
		_ids[index] = ""
		_counts[index] = 0
	var slot := 0
	for item_id in order:
		var item := registry.get_item(item_id)
		var cap := item.max_stack if item != null else 1
		var left: int = totals[item_id]
		while left > 0 and slot < _ids.size():
			var put := mini(left, cap)
			_ids[slot] = item_id
			_counts[slot] = put
			left -= put
			slot += 1
	changed.emit()


func clear() -> void:
	for index in _ids.size():
		_ids[index] = ""
		_counts[index] = 0
	changed.emit()


# --- saving ----------------------------------------------------------------

## JSON-safe. Empty slots are written as empty arrays.
func to_dict() -> Dictionary:
	var slots: Array = []
	for index in _ids.size():
		slots.append([_ids[index], _counts[index]] if _counts[index] > 0 else [])
	return {"version": 1, "max_weight": max_weight, "slots": slots}


## Loads a saved dictionary into this inventory (the UI keeps its reference).
## Saved slots beyond this inventory's size, and what is over a stack size you have lowered since, go to
## other stacks and free slots. Nothing is dropped silently: a stack whose id the registry no longer
## knows, or that cannot be placed in full, is counted in the return value, and add_failed tells you
## the item and the amount that did not fit. Loading emits no item_added.
func apply_dict(data: Dictionary) -> int:
	var skipped := 0
	for index in _ids.size():
		_ids[index] = ""
		_counts[index] = 0
	max_weight = float(data.get("max_weight", max_weight))
	var slots = data.get("slots", [])
	if not slots is Array:
		return 0
	var overflow: Array = []
	for index in (slots as Array).size():
		var entry = slots[index]
		if not entry is Array or (entry as Array).size() < 2:
			continue
		var item_id := str(entry[0])
		var count := int(entry[1])
		var item := registry.get_item(item_id)
		if item == null or count <= 0:
			skipped += 1
		elif index < _ids.size():
			_ids[index] = item_id
			_counts[index] = mini(count, item.max_stack)
			if count > item.max_stack:
				overflow.append([item_id, count - item.max_stack])
		else:
			overflow.append([item_id, count])
	for entry in overflow:
		var left := _restore(entry[0], entry[1])
		if left > 0:
			skipped += 1
			add_failed.emit(entry[0], left)
	changed.emit()
	return skipped


# Puts loaded goods into matching stacks and free slots without announcing a pick-up. Returns what did not fit.
func _restore(item_id: String, amount: int) -> int:
	var cap := registry.get_item(item_id).max_stack
	var left := mini(amount, space_for(item_id))
	var placed := left
	for index in _ids.size():
		if left > 0 and _ids[index] == item_id and _counts[index] > 0:
			var put := mini(left, cap - _counts[index])
			_counts[index] += put
			left -= put
	for index in _ids.size():
		if left > 0 and _counts[index] <= 0:
			var put := mini(left, cap)
			_ids[index] = item_id
			_counts[index] = put
			left -= put
	return amount - placed


static func from_dict(data: Dictionary, p_registry: KlvItemRegistry) -> KlvInventory:
	var saved = data.get("slots", [])
	var inventory := KlvInventory.new(p_registry, (saved as Array).size() if saved is Array else 24)
	inventory.apply_dict(data)
	return inventory
