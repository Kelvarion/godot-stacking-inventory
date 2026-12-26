extends RefCounted
## Item pictures for the demo: Kenney's 16 pixel tiles plus a small sheet of our own.

const SHEETS := {
	"dungeon": preload("res://demo/art/tiny_dungeon.png"), "town": preload("res://demo/art/tiny_town.png"), "items": preload("res://demo/art/items.png"),
}
const PLACES := {
	"wood": ["town", 106],
	"stone": ["items", 1],
	"iron_ore": ["items", 0],
	"iron_ingot": ["items", 2],
	"leather": ["items", 3],
	"slime_gel": ["items", 4],
	"herb": ["items", 5],
	"crystal_shard": ["items", 6],
	"health_potion": ["dungeon", 115],
	"bread": ["items", 7],
	"wooden_club": ["dungeon", 107],
	"iron_sword": ["dungeon", 104],
	"leather_cap": ["items", 8],
	"iron_helm": ["items", 9],
	"leather_vest": ["items", 10],
	"iron_plate": ["items", 11],
	"slime_ring": ["items", 12],
	"lucky_charm": ["items", 13],
	"old_key": ["town", 117],
}


static func of(item_id: String) -> Texture2D:
	if not PLACES.has(item_id):
		return null
	var place: Array = PLACES[item_id]
	var icon := AtlasTexture.new()
	icon.atlas = SHEETS[place[0]]
	icon.region = Rect2(int(place[1]) % 12 * 16, floori(int(place[1]) / 12.0) * 16, 16, 16)
	return icon
