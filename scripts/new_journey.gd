extends RefCounted
## Construct and validate a complete detached journey before the controller swaps it.
const World = preload("res://scripts/original_world.gd")
const Creation = preload("res://scripts/character_creation.gd")
const FLOATING_GATE := Vector2i(35, 36)

static func create(character_name: String, rolls: Dictionary) -> Dictionary:
	if not Creation.valid_name(character_name) or not Creation.valid_values(rolls):
		return {"ok": false, "error": "Enter a name and select a complete portal roll."}
	var candidate = World.new()
	var character := {"name": character_name, "hp": rolls.hp, "max_hp": rolls.hp,
		"speed": 13, "speed_revealed": false, "stat_display": {}, "alignment": 128,
		"unnoticeability": 32, "treasure_finding": 0, "level": 0, "experience": 0,
		"required_experience": 200, "stealth": 22, "fatigue": 0, "digestion": 0,
		"hunger_rate": 0.5, "thirst_rate": 0.5, "fatigue_rate": 0.5}
	for stat in candidate.CharacterStats.PRIMARY:
		if stat != "speed":
			character[stat] = rolls[stat]
		character[stat + "_bonus"] = 0
		character[stat + "_penalty"] = 0
	# Preserve one gold plus rolled copper in the existing denomination system.
	var wealth_copper: int = 100 + rolls.copper
	character.gold = int(wealth_copper / 100)
	character.silver = int((wealth_copper % 100) / 10)
	character.copper = wealth_copper % 10
	candidate.character = character
	candidate.inventory = []
	candidate.provisions = {"food": 3, "water": 3}
	# Approved clean-start adaptation; S09 retains ownership of metabolism rules.
	candidate.needs = {"hunger": 0, "thirst": 0}
	candidate.position = FLOATING_GATE
	# ST heading zero corresponds to north; centered tiles omit original sub-tile
	# positioning. Full cold-start heading provenance remains qualified in S07 notes.
	candidate.facing = 0
	candidate.journey_effects = candidate.JourneyEffects.new(character, candidate.game_time_boundary())
	candidate.journal = "You arrive at the Floating Gate in the City Square. Your journey begins."
	# Reuse the complete current-version validator, including effects and clock.
	if candidate._validated_save(candidate.save_snapshot()).is_empty():
		return {"ok": false, "error": "The new journey could not be initialized."}
	return {"ok": true, "world": candidate}
