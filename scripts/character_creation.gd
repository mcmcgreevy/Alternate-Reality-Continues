extends RefCounted
## Detached portal draft. RNG and real-time animation never touch a journey.
## Source sums: Kroah ST characterCreation.html. Cadence is an approved adaptation.
const FIELDS := ["stamina", "charisma", "strength", "intelligence", "wisdom", "skill", "hp", "copper"]
const LABELS := ["STA", "CHR", "STR", "INT", "WIS", "SKL", "HP"]
const LANE_SECONDS := 0.5
const STEP_SECONDS := LANE_SECONDS / 8.0
var generator := RandomNumberGenerator.new()
var values: Dictionary = {}
var elapsed_seconds := 0.0
var next_lane := 0

func _init(seed_value: int = -1) -> void:
	if seed_value == -1:
		generator.randomize()
	else:
		generator.seed = seed_value

## Inject all 24 draws to check exact sums without sampling-based assertions.
static func from_draws(draws: Array) -> Dictionary:
	if draws.size() != 24:
		return {}
	var result := {}
	for lane in range(8):
		var maximum := 63 if lane == 7 else 7
		var value := 63 if lane == 7 else 3
		for draw in draws.slice(lane * 3, lane * 3 + 3):
			if not draw is int or draw < 0 or draw > maximum:
				return {}
			value += draw
		result[FIELDS[lane]] = value
	return result

static func valid_values(rolls: Dictionary) -> bool:
	if rolls.size() != FIELDS.size():
		return false
	for field in FIELDS:
		var value = rolls.get(field)
		if not value is int or value < (63 if field == "copper" else 3) or value > (252 if field == "copper" else 24):
			return false
	return true

static func valid_name(value: String) -> bool:
	if value != value.strip_edges() or value.is_empty() or value.length() > 31:
		return false
	for index in range(value.length()):
		if value.unicode_at(index) < 32 or value.unicode_at(index) == 127:
			return false
	return true

func roll_lane(lane: int) -> void:
	var maximum := 63 if lane == 7 else 7
	var value := 63 if lane == 7 else 3
	for draw in range(3):
		value += generator.randi_range(0, maximum)
	values[FIELDS[lane]] = value

func begin() -> void:
	elapsed_seconds = 0.0
	next_lane = 0
	for lane in range(8):
		roll_lane(lane)

func advance(real_seconds: float) -> void:
	if not is_finite(real_seconds) or real_seconds <= 0:
		return
	# Animation drops long-frame excess rather than spending minutes rerolling
	# unseen values. This is presentation time, never elapsed simulation time.
	elapsed_seconds += minf(real_seconds, LANE_SECONDS)
	while elapsed_seconds >= STEP_SECONDS:
		elapsed_seconds -= STEP_SECONDS
		roll_lane(next_lane)
		next_lane = (next_lane + 1) % 8
