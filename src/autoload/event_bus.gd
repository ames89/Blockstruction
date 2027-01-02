extends Node
## Global signals. Closed list: add new ones here.

@warning_ignore_start("unused_signal")

signal jumped
signal dashed
signal wall_jumped
signal landed(speed: float)
signal pounded(at: Vector3)
signal block_hit(at: Vector3i, block: int)
signal block_broken(at: Vector3i, block: int)
signal picked_up(kind: int)
signal hurt(amount: int)
signal died(reason: String)
signal respawned(cp: String)
signal checkpoint_reached(cp: String)
signal glide_started
signal glide_ended(reason: String)
signal attacked
signal swung  ## every staff swing, hit or miss
signal weapon_hit(at: Vector3, killed: bool)  ## a weapon landed on a target, not on a block
signal weapon_broken
signal enemy_hit(id: String)
signal enemy_died(id: String, at: Vector3)
signal radio(line_id: String)
signal hint(hint_id: String)
signal story(flag: String)
signal chapter_ended
signal parried(at: Vector3)  ## the player blocked an attack (T25)
