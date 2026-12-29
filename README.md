# Stacking Inventory for Godot 4

A slot-based inventory with stacking, a slot limit and an optional weight limit, in typed GDScript. `add_item()`
returns whatever did not fit, so nothing is lost silently, and the whole inventory saves as plain JSON-safe data.

![The stacking inventory demo scene](preview.png)

**Try it in your browser:** the [playable demo on the itch.io page](https://kelvarion.itch.io/godot-stacking-inventory) runs the full kit (press Run).
The picture and this repository are the free stacking inventory only.

If this saved you an hour, a quick star rating or 1-line comment on our itch.io page helps a tiny indie studio show up in search.
[Rate or comment on itch.io](https://kelvarion.itch.io/godot-stacking-inventory)

Tested on Godot 4.3, 4.7.2 and 4.8 (standard build, Windows). Web, mobile and C# projects have not been tested.

## Try it

Open `project.godot` and press F5. `1`-`4` add items, `R` removes wood, `S` sorts, `X` clears.

## Add it to your game

Copy `addons/kelvarion_items/` into your project.

```gdscript
var registry := KlvItemRegistry.new()
registry.register(KlvItem.make("wood", "Timber", "resource", 99, 0.5))
var bag := KlvInventory.new(registry, 12, 40.0)
var leftover := bag.add_item("wood", 120)   # 80 fit by weight, 40 come back

bag.remove_item("wood", 5)       # returns how many were taken
bag.count_of("wood")             # 75
bag.move_slot(0, 3)              # move, merge or swap
bag.sort_items()
var saved := bag.to_dict()       # plain JSON-safe data
bag.apply_dict(saved)            # skips ids you no longer have
```

Limits: no UI panel and no drag and drop in this sample; items are ids and counts (no durability or per-item data).

## Tests and art

Checked by automated tests.
The demo uses pixel art by Kenney (CC0) and the font Jersey 15 (SIL OFL 1.1), see `demo/art/CREDITS.txt`.

## License

[MIT](LICENSE).

## More

- Tutorial for the full kit: <https://kelvarionworks.com/assets/docs/inventory-crafting/tutorial/>
- Documentation: <https://kelvarionworks.com/assets/docs/inventory-crafting/>
- This sample on itch.io: <https://kelvarion.itch.io/godot-stacking-inventory>
- The full Inventory, Equipment & Crafting Kit (separate paid kit with equipment slots and stats, batch
  crafting with unlockable recipes, weighted loot drops and an inventory panel, not in this repository):
  <https://kelvarionworks.com/assets/?utm_source=github#godot-inventory-crafting>
