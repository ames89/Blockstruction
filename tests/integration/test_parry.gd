extends GutTest

const ARENA: PackedScene = preload("res://tests/scenes/arena.tscn")

var input: Types.InputState
var _saved_nosave: String = ""
var _saved_enemy: String = ""


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	_saved_enemy = Debug.get_arg("enemy")
	Debug.set_arg("nosave")
	Debug.set_arg("enemy", "none")
	Game.reset()
	HitStop.reset()
	input = Types.InputState.new()
	InputRouter.override(input)


func after_each() -> void:
	InputRouter.clear_override()
	HitStop.reset()
	Game.reset()
	Debug.set_arg("nosave", _saved_nosave)
	Debug.set_arg("enemy", _saved_enemy)


func _armed_arena() -> Node3D:
	var arena: Node3D = ARENA.instantiate() as Node3D
	add_child_autofree(arena)
	assert_true((arena.get_node("Player") as PlayerBody).arm_staff())
	await wait_physics_frames(30)
	return arena


## A still soldier in front of the player, inside the swing.
func _soldier_ahead(arena: Node3D) -> EnemyBase:
	var made: Variant = arena.call("spawn", "soldier", Vector2(24.5, 32.5))
	var soldier: EnemyBase = made
	soldier.set_physics_process(false)
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	var forward: Vector3 = -arena.get_viewport().get_camera_3d().global_basis.z
	soldier.global_position = (
		player.global_position + Vector3(forward.x, 0.0, forward.z).normalized() * 1.5
	)
	return soldier


func _strike_now(soldier: EnemyBase, player: PlayerBody) -> bool:
	return player.hurt(3, soldier.global_position, soldier)


func test_a_staff_parry_keeps_the_voxels_and_fills_the_bar() -> void:
	var arena: Node3D = await _armed_arena()
	var soldier: EnemyBase = _soldier_ahead(arena)
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	Game.bag.add(Types.VoxelKind.GENERIC, 10)
	var before: int = Game.bag.total()
	watch_signals(EventBus)
	player.parry.press(true)
	assert_false(_strike_now(soldier, player))
	assert_eq(Game.bag.total(), before)
	assert_eq(soldier.stagger.value, Cfg.Parry.STAGGER_STAFF_PARRY)
	assert_signal_emit_count(EventBus, "parried", 1)


func test_a_dash_parries_the_soldier() -> void:
	var arena: Node3D = await _armed_arena()
	var soldier: EnemyBase = _soldier_ahead(arena)
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	Game.bag.add(Types.VoxelKind.GENERIC, 10)
	var before: int = Game.bag.total()
	input.dash_pressed = true
	for _i: int in 30:
		if soldier.hp < Cfg.Enemies.SOLDIER_HP:
			break
		await get_tree().physics_frame
	assert_false(_strike_now(soldier, player))
	assert_eq(Game.bag.total(), before)
	assert_eq(
		soldier.stagger.value, Cfg.Parry.STAGGER_HIT + Cfg.Parry.STAGGER_DASH_PARRY, "hit and parry"
	)


func test_parrying_the_thief_loses_no_voxels() -> void:
	var arena: Node3D = await _armed_arena()
	var made: Variant = arena.call("spawn", "thief", Vector2(24.5, 31.0))
	var thief: EnemyBase = made
	thief.set_physics_process(false)
	var player: PlayerBody = arena.get_node("Player") as PlayerBody
	Game.bag.add(Types.VoxelKind.GENERIC, 10)
	var before: int = Game.bag.total()
	player.parry.press(true)
	assert_eq(player.steal(5, thief), -1)
	assert_eq(Game.bag.total(), before)
	assert_gt(thief.stagger.value, 0.0)
