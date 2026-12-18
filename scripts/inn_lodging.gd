extends RefCounted
## Kroah ST City v2 Sleeping, rows 120-129 and 142-148. Marker order matters.
const HOUR_US := 3600000000
const FACTORS := [100, 200, 50, 600, 300, 75, 800]
const BASE := [10, 20, 30, 40, 50, 100, 200, 400, 800, 1600]
const REST := [30, 45, 60, 85, 100, 140, 170, 200, 240, 255]
const ROOMS := ["Common floor", "Bed without bath", "Bed with shared bath",
	"Room with shared bath", "Room with bath", "Premium room", "Deluxe room",
	"Small suite", "Suite", "Best suite"]

static func at_counter(world: RefCounted) -> bool:
	# One exterior interaction. Never turn a footprint or a generic 28 into a route.
	return world.chapter == "city" and world.position == Vector2i(9, 43) and world.facing == 2 \
		and not world.is_travelling() and world.edge(world.position, 2) == 28

static func quote(marker: Variant, tier: Variant, hours: Variant) -> Dictionary:
	if not marker is int or marker < 0 or marker >= FACTORS.size() \
			or not tier is int or tier < 0 or tier >= ROOMS.size() \
			or not hours is int or hours < 1 or hours > 12:
		return {}
	return {"marker": marker, "tier": tier, "hours": hours, "threshold": REST[tier],
		"copper": int(BASE[tier] * FACTORS[marker] / 100)}

static func recover(character: Dictionary, stream: RefCounted, offer: Dictionary, hour: int, at: int) -> Dictionary:
	# Consume the shared stream even at full health. Keep excess HP intact.
	var rested: bool = stream.next_metabolism_byte() < offer.threshold
	var healed := clampi(int(character.max_hp) - int(character.hp), 0, 6) if rested else 0
	character.hp += healed
	return {"kind": "sleep", "at": at, "elapsed_hour": hour, "restful": rested,
		"requested_fatigue_reduction": 7 if rested else 1, "healed": healed}
