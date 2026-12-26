# AGENTS.md: Kelvarion Stacking Inventory (free Lite of the Inventory, Equipment & Crafting Kit) for Godot 4

For coding assistants. The API below is taken from the kit's own source files in `addons/kelvarion_items/`. If this file and the source disagree, the source is right.

Tested on: Godot 4.3, 4.7.2 and 4.8 (standard build, Windows). Not tested: .NET, web, mobile, Godot 3.
Plain typed GDScript: no plugin to enable, no autoloads, no dependencies. Every class name starts with `Klv`. Copy the `addons/kelvarion_items/` folder into your project.
The walkthrough with runnable examples is `README.txt` in this folder: read the section for the class you are using before you write code.

## Rules that cause most mistakes
- Items are ids and counts: `KlvItem.make(id, name, category, max_stack, weight)` registered in a `KlvItemRegistry`; never rename an id after you ship.
- `add_item(id, count)` returns the LEFTOVER that did not fit; `remove_item` returns how many were taken. `max_weight` of 0 means no weight limit.
- `to_dict()` / `apply_dict()` give plain JSON-safe data.
- The Lite has only `KlvInventory`, `KlvItem` and `KlvItemRegistry`. Equipment, crafting, loot and the panel are in the full kit: do not write code that uses `KlvEquipment`, `KlvCraftingSystem`, `KlvLootTable`, `KlvInventoryPanel` or `KlvEquipmentPanel` in a project that has the Lite alone.

## Godot 3 idioms: do not use them
This is Godot 4 GDScript 2.0. Write the Godot 4 form:
- `@export var x: float = 1.0`, not `export var x = 1.0`; `@onready var n = $Child`, not `onready var`.
- `signal.connect(callable)` and `signal.emit(args)`, not `connect("signal", self, "method")` or `emit_signal(...)`.
- `await get_tree().process_frame`, not `yield(...)`. `PackedScene.instantiate()`, not `instance()`.
- `StringName` literals such as `&"coin"`. `Callable`, not `FuncRef`. `FileAccess.open(...)`, not `File.new()`.
- `class_name` classes are global: use `KlvSomething.new()` directly instead of `preload`-ing the script. If the editor reports an unknown `Klv` class, let it finish importing or reopen the project once.

## Run it
The Lite has no test suite. Open `project.godot` and press F5 for the demo, or run headless: `godot --headless --path . --import` once, then your own scene.

## API (from the source)

### KlvInventory  (extends RefCounted, `kelvarion_items/core/inventory.gd`)
A slot-based inventory with stacking, a slot limit and a weight limit. No scene or UI code lives here, so it also runs on a dedicated server. add_item, remove_item, count_of and has_item are the four calls that KlvCraftingSystem, KlvEquipment and KlvLootDropper use, so those work on any object with the same four methods.
```gdscript
var bag := KlvInventory.new(registry, 24, 60.0)
var leftover := bag.add_item("iron_ore", 30)   # what did not fit
bag.remove_item("iron_ore", 5)                 # how many were taken
save["bag"] = bag.to_dict()
```

Signals:
```gdscript
signal changed
signal item_added(item_id: String, amount: int)
signal item_removed(item_id: String, amount: int)
## Emitted when add_item() could not place everything.
signal add_failed(item_id: String, leftover: int)
```
Constants:
```gdscript
const MAX_SLOTS := 1024
```
Public variables:
```gdscript
var registry: KlvItemRegistry
## 0 or less means no weight limit.
var max_weight := 0.0
```
Methods (`_init` is the constructor):
```gdscript
func _init(p_registry: KlvItemRegistry = null, p_slots := 24, p_max_weight := 0.0) -> void
func slot_count() -> int
func slot_item_id(index: int) -> String
func slot_amount(index: int) -> int
func is_slot_empty(index: int) -> bool
func free_slots() -> int
func count_of(item_id: String) -> int
func has_item(item_id: String, amount := 1) -> bool
func total_weight() -> float
## How many more of this item would fit right now (slots, stacks and weight).
func space_for(item_id: String) -> int
## Returns the leftover that did not fit (0 means everything was added).
func add_item(item_id: String, amount := 1) -> int
## Returns how many were really taken. Emptier stacks are emptied first.
func remove_item(item_id: String, amount := 1) -> int
## Removes everything in one slot and returns {"id", "count"}.
func take_slot(index: int) -> Dictionary
## Moves a slot onto another: merges equal items up to the stack size, otherwise swaps. With an amount it moves only that many (a split).
func move_slot(from: int, to: int, amount := -1) -> bool
## Splits half of a stack into the first empty slot.
func split_slot(index: int) -> bool
## Groups by category, then name, and merges partial stacks.
func sort_items() -> void
func clear() -> void
## JSON-safe. Empty slots are written as empty arrays.
func to_dict() -> Dictionary
## Loads a saved dictionary into this inventory (the UI keeps its reference). Stacks whose id the registry no longer knows are skipped; the return value says how many. Saved slots beyond this inventory's size go to free slots.
func apply_dict(data: Dictionary) -> int
static func from_dict(data: Dictionary, p_registry: KlvItemRegistry) -> KlvInventory
```

### KlvItem  (extends RefCounted, `kelvarion_items/core/item.gd`)
One kind of item. Plain data, no scene needed.
```gdscript
var sword := KlvItem.make("iron_sword", "Iron Sword", "weapon", 1, 3.0)
sword.equip_slot = "weapon"
sword.modifiers = {"attack": 6.0}
```

Public variables:
```gdscript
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
```
Methods (`_init` is the constructor):
```gdscript
static func make(p_id: String, p_name: String, p_category := "resource", p_max_stack := 99, p_weight := 0.0) -> KlvItem
func is_equipment() -> bool
## "+6 attack, +2 defense" for tooltips.
func modifier_text() -> String
func to_dict() -> Dictionary
static func from_dict(data: Dictionary) -> KlvItem
```

### KlvItemRegistry  (extends RefCounted, `kelvarion_items/core/item_registry.gd`)
Every item your game knows about, looked up by id.

Methods (`_init` is the constructor):
```gdscript
## Adds an item, or replaces the one with the same id.
func register(item: KlvItem) -> KlvItem
func get_item(id: String) -> KlvItem
func knows(id: String) -> bool
func size() -> int
## Ids in the order they were registered.
func ids() -> Array[String]
func in_category(category: String) -> Array[KlvItem]
func name_of(id: String) -> String
func to_dict() -> Dictionary
static func from_dict(data: Dictionary) -> KlvItemRegistry
```

License: see LICENSE.txt in this folder.
