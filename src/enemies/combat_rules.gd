class_name CombatRules
extends RefCounted
## Pure rules of the player's attacks and of enemy loot.


## Voxels an enemy bursts into. A staff finisher pays more.
static func loot_count(base: int, stolen: int, source: String) -> int:
	var total: int = base
	if source == "staff":
		total = ceili(base * Cfg.Staff.FINISHER_LOOT_MULT)
	return total + stolen


## Damage of each source of player damage.
static func damage_of(source: String) -> int:
	match source:
		"dash":
			return Cfg.Attack.DASH_DAMAGE
		"stomp":
			return Cfg.Attack.STOMP_DAMAGE
		"pound":
			return Cfg.Attack.POUND_DAMAGE
		"staff":
			return Cfg.Staff.DAMAGE
	return 0


## Whether an attack cuts limbs: only weapons held in hand.
static func cuts(source: String) -> bool:
	return source == "staff" or source == "sword"


## Real seconds the game freezes when a weapon lands.
static func weapon_pause(killed: bool) -> float:
	return Cfg.Attack.FINISHER_HITSTOP if killed else Cfg.Attack.WEAPON_HITSTOP


static func dash_lands(player_pos: Vector3, enemy_pos: Vector3) -> bool:
	return player_pos.distance_to(enemy_pos) <= Cfg.Attack.CONTACT_REACH


## Falling fast, above the enemy and over it.
static func stomp_lands(player_pos: Vector3, fall_speed: float, enemy_pos: Vector3) -> bool:
	if fall_speed < Cfg.Attack.STOMP_MIN_SPEED:
		return false
	return (
		player_pos.y > enemy_pos.y and player_pos.distance_to(enemy_pos) <= Cfg.Attack.CONTACT_REACH
	)


## `feet` is where the pound hits the floor.
static func pound_lands(feet: Vector3, enemy_pos: Vector3) -> bool:
	var offset: Vector3 = enemy_pos - feet
	return (
		Vector3(offset.x, 0.0, offset.z).length() <= Cfg.Player.POUND_RADIUS
		and absf(offset.y) <= Cfg.Attack.POUND_HEIGHT_TOLERANCE
	)


## Whether a noise at `noise_at` level `noise_value` reaches a resting enemy.
static func hears(enemy_pos: Vector3, player_pos: Vector3, noise_value: float) -> bool:
	if noise_value <= 0.0:
		return false
	var radius: float = (
		Cfg.NoiseLevel.ALERT_RADIUS_BASE + Cfg.NoiseLevel.ALERT_RADIUS_PER_NOISE * noise_value
	)
	return enemy_pos.distance_to(player_pos) <= radius
