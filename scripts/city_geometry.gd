extends RefCounted
## Remake geometry revision, separate from the historical map identity.
## Revision 1 corrects S108's geometry; revision 2 gives its three ordinary
## two-way doors one persistent state (approved remake choice, 2026-11-29).
const REVISION := 2
const RETIRED_DOOR_KEYS := ["city:26,34:2", "city:26,35:0"]
const ADDED_DOOR_KEYS := ["city:10,30:2", "city:10,31:0", "city:11,31:1",
	"city:12,31:3", "city:10,32:1", "city:11,32:3"]
const SHARED_DOOR_PAIRS := [
	["city:10,30:2", "city:10,31:0"],
	["city:11,31:1", "city:12,31:3"],
	["city:10,32:1", "city:11,32:3"],
]

static func open_state_key(approached_face_key: String) -> String:
	for pair in SHARED_DOOR_PAIRS:
		if approached_face_key in pair:
			return pair[0]
	return approached_face_key

static func normalized_doors(saved_doors: Dictionary, legacy_geometry: bool) -> Dictionary:
	var result := saved_doors.duplicate(true)
	for key in RETIRED_DOOR_KEYS:
		result.erase(key)
	if legacy_geometry:
		# Old validation accepted arbitrary keys. These six faces were walls, so
		# a legacy key cannot represent a legitimate opening of the new door.
		for key in ADDED_DOOR_KEYS:
			result.erase(key)
	# Revision-1 playtests could open either face. Preserve that player action
	# by merging with OR, then retain a single key; never mirror arbitrary faces.
	for pair in SHARED_DOOR_PAIRS:
		if result.has(pair[0]) or result.has(pair[1]):
			result[pair[0]] = result.get(pair[0], false) or result.get(pair[1], false)
			result.erase(pair[1])
	# Preserve unrelated/unknown keys and all other directional door state.
	return result
