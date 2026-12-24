extends GutTest

const ARENA: PackedScene = preload("res://tests/scenes/arena.tscn")
const WALL_Z: int = 36
const SOLDIER_AT: Vector2 = Vector2(24.5, 32.5)

var input: Types.InputState
var _saved_nosave: String = ""
var _saved_enemy: String = ""
var _saved_count: String = ""


func before_each() -> void:
	_saved_nosave = Debug.get_arg("nosave")
	_saved_enemy = Debug.get_arg("enemy")
	_saved_count = Debug.get_arg("count")
	Debug.set_arg("nosave")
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
	Debug.set_arg("count", _saved_count)


func _arena(only: String = "none") -> Node3D:
	Debug.set_arg("enemy", only)
	var arena: Node3D = ARENA.instantiate() as Node3D
	add_child_autofree(arena)
	return arena


func _player(arena: Node3D) -> PlayerBody:
	return arena.get_node("Player") as PlayerBody


func _wall(arena: Node3D) -> void:
	var world: VoxelWorld = arena.get_node("VoxelWorld") as VoxelWorld
	world.grid.fill_box(Vector3i(14, 6, WALL_Z), Vector3i(34, 14, WALL_Z), Types.BlockId.STONE)


func _enemy(arena: Node3D, kind: String, at: Vector2 = SOLDIER_AT) -> EnemyBase:
	var made: Variant = arena.call("spawn", kind, at)
	assert_true(made is EnemyBase)
	var enemy: EnemyBase = made
	return enemy


func test_soldier_does_not_see_through_a_wall() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	_wall(arena)
	var soldier: EnemyBase = _enemy(arena, "soldier")
	player.respawn_at(Vector3(24.5, 6.6, 40.5))
	await wait_physics_frames(30)
	assert_eq(soldier.state, "PATROL", "the wall hides the player")
	var world: VoxelWorld = arena.get_node("VoxelWorld") as VoxelWorld
	world.grid.fill_box(Vector3i(14, 6, WALL_Z), Vector3i(34, 14, WALL_Z), Types.BlockId.AIR)
	await wait_physics_frames(5)
	assert_eq(soldier.state, "CHASE", "without the wall it sees the player")


func test_dash_costs_a_soldier_one_hit_point_and_the_player_nothing() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	var soldier: EnemyBase = _enemy(arena, "soldier")
	player.respawn_at(Vector3(24.5, 6.6, 35.2))
	await wait_physics_frames(2)
	watch_signals(EventBus)
	input.move = Vector2(0, -1)
	input.dash_pressed = true
	await wait_physics_frames(20)
	assert_eq(soldier.hp, Cfg.Enemies.SOLDIER_HP - Cfg.Attack.DASH_DAMAGE)
	assert_signal_not_emitted(EventBus, "hurt")
	assert_eq(Game.bag.total(), 30, "the player lost nothing")
	assert_eq(player.motor.air_dashes, Cfg.Player.AIR_DASHES, "the dash is recharged")


func test_pound_next_to_a_soldier_costs_it_two() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	var soldier: EnemyBase = _enemy(arena, "soldier")
	await wait_physics_frames(3)
	player.respawn_at(soldier.global_position + Vector3(0.0, 2.5, 1.5))
	watch_signals(EventBus)
	input.pound_pressed = true
	await wait_physics_frames(1)
	input.pound_pressed = false
	await wait_physics_frames(30)
	assert_eq(soldier.hp, Cfg.Enemies.SOLDIER_HP - Cfg.Attack.POUND_DAMAGE)
	assert_signal_not_emitted(EventBus, "hurt")
	assert_eq(Game.bag.total(), 30)


func test_pound_far_from_a_soldier_does_not_reach() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	var soldier: EnemyBase = _enemy(arena, "soldier")
	soldier.set_physics_process(false)
	await wait_physics_frames(3)
	player.respawn_at(soldier.global_position + Vector3(0.0, 2.5, 3.0))
	input.pound_pressed = true
	await wait_physics_frames(1)
	input.pound_pressed = false
	await wait_physics_frames(30)
	assert_eq(soldier.hp, Cfg.Enemies.SOLDIER_HP)


func test_ground_pound_alerts_a_resting_soldier() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	var soldier: EnemyBase = _enemy(arena, "soldier")
	_wall(arena)
	player.respawn_at(Vector3(24.5, 8.0, 40.5))
	await wait_physics_frames(3)
	assert_eq(soldier.state, "PATROL")
	input.pound_pressed = true
	await wait_physics_frames(1)
	input.pound_pressed = false
	await wait_physics_frames(40)
	assert_eq(soldier.state, "ALERT")
	assert_almost_eq(soldier.alert_target.z, 40.5, 1.0)


func test_three_staff_hits_kill_a_soldier_and_burst_into_eight_voxels() -> void:
	var arena: Node3D = _arena("soldier")
	var player: PlayerBody = _player(arena)
	var pickups: PickupSystem = arena.get_node("PickupSystem") as PickupSystem
	var soldier: EnemyBase = null
	for child: Node in arena.get_children():
		if child is EnemyBase:
			soldier = child as EnemyBase
	assert_true(player.arm_staff())
	await wait_physics_frames(30)
	pickups.clear()
	pickups.set_physics_process(false)
	var forward: Vector3 = -arena.get_viewport().get_camera_3d().global_basis.z
	soldier.set_physics_process(false)
	soldier.global_position = (
		player.global_position + Vector3(forward.x, 0.0, forward.z).normalized() * 1.2
	)
	watch_signals(EventBus)
	for _i: int in 3:
		input.attack_pressed = true
		await wait_physics_frames(2)
		# Every hit freezes the game (HitStop) and the cooldown with it, so the
		# frames until the next swing are not fixed.
		await wait_until(func() -> bool: return player.staff.cooldown <= 0.0, 2.0)
	assert_signal_emit_count(EventBus, "enemy_died", 1)
	assert_eq(pickups.count(), 8, "ceil(5 * 1.5)")


func test_elite_soldier_drops_ten_voxels_and_a_fragment() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	var pickups: PickupSystem = arena.get_node("PickupSystem") as PickupSystem
	var elite: EnemyBase = _enemy(arena, "soldier_elite")
	assert_eq(elite.hp, Cfg.Enemies.ELITE_SOLDIER_HP)
	await wait_physics_frames(2)
	pickups.clear()
	pickups.set_physics_process(false)
	elite.take_hit(6, "dash")
	await wait_physics_frames(2)
	assert_eq(pickups.count(), Cfg.Enemies.ELITE_LOOT)
	var fragments: Array[Node] = get_tree().get_nodes_in_group(FragmentPickup.GROUP)
	assert_eq(fragments.size(), 1)
	watch_signals(EventBus)
	player.respawn_at((fragments[0] as Node3D).global_position)
	await wait_physics_frames(5)
	assert_signal_emitted_with_parameters(EventBus, "story", ["fragment:F1"])


func test_bullet_does_not_hurt_during_a_dash() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	await wait_physics_frames(3)
	watch_signals(EventBus)
	input.move = Vector2(0, -1)
	input.dash_pressed = true
	await wait_physics_frames(3)
	assert_eq(player.motor.state, PlayerMotor.State.DASH)
	var bullet: TurretBullet = TurretBullet.new()
	bullet.damage = Cfg.Enemies.TURRET_DAMAGE
	arena.add_child(bullet)
	bullet.global_position = player.global_position
	await wait_physics_frames(3)
	assert_signal_not_emitted(EventBus, "hurt")
	assert_eq(Game.bag.total(), 30)


func test_bullet_hurts_when_there_is_no_dash() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	await wait_physics_frames(10)
	watch_signals(EventBus)
	var bullet: TurretBullet = TurretBullet.new()
	bullet.damage = Cfg.Enemies.TURRET_DAMAGE
	arena.add_child(bullet)
	bullet.global_position = player.global_position
	await wait_physics_frames(3)
	assert_signal_emit_count(EventBus, "hurt", 1)
	assert_eq(Game.bag.total(), 30 - Cfg.Enemies.TURRET_DAMAGE)


func test_wall_destroys_a_bullet() -> void:
	var arena: Node3D = _arena()
	await wait_physics_frames(3)
	var bullet: TurretBullet = TurretBullet.new()
	bullet.damage = Cfg.Enemies.TURRET_DAMAGE
	arena.add_child(bullet)
	bullet.global_position = Vector3(10.5, 7.5, 10.5)
	bullet.velocity = Vector3(0, -14.0, 0)
	await wait_physics_frames(30)
	assert_false(is_instance_valid(bullet), "the floor destroyed it")


func test_turret_shoots_the_player() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	var turret: EnemyBase = _enemy(arena, "turret", Vector2(24.5, 28.5))
	player.respawn_at(Vector3(24.5, 6.6, 40.5))
	await wait_physics_frames(3)
	watch_signals(EventBus)
	await wait_physics_frames(240)
	assert_eq(turret.state, "AIM")
	assert_signal_emit_count(EventBus, "hurt", 1)


func test_thief_steals_five_and_flees() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	var thief: EnemyBase = _enemy(arena, "thief", Vector2(24.5, 39.5))
	player.respawn_at(Vector3(24.5, 6.6, 40.5))
	watch_signals(EventBus)
	await wait_physics_frames(30)
	assert_eq(Game.bag.total(), 25)
	assert_eq((thief.brain as ThiefBrain).stolen, 5)
	assert_eq(thief.state, "FLEE")
	assert_signal_emit_count(EventBus, "hurt", 1)


func test_player_cannot_be_robbed_during_a_dash_or_while_hurt() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	await wait_physics_frames(10)
	player.motor.state = PlayerMotor.State.DASH
	assert_eq(player.steal(5), -1)
	assert_eq(Game.bag.total(), 30)
	player.motor.state = PlayerMotor.State.AIR
	assert_eq(player.steal(5), 5)
	assert_eq(Game.bag.total(), 25)
	player.hurt(1, Vector3.ZERO)
	assert_eq(player.steal(5), -1, "the hurt blink protects too")


func test_a_thief_next_to_a_dashing_player_steals_nothing() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	var thief: EnemyBase = _enemy(arena, "thief", Vector2(24.5, 40.0))
	player.respawn_at(Vector3(24.5, 6.6, 40.5))
	input.move = Vector2(0, 1)
	input.dash_pressed = true
	await wait_physics_frames(1)
	input.dash_pressed = false
	input.move = Vector2.ZERO
	assert_eq(player.motor.state, PlayerMotor.State.DASH)
	await wait_physics_frames(1)
	assert_eq(Game.bag.total(), 30)
	assert_eq((thief.brain as ThiefBrain).stolen, 0)


func test_killing_the_thief_drops_what_it_stole() -> void:
	var arena: Node3D = _arena()
	var pickups: PickupSystem = arena.get_node("PickupSystem") as PickupSystem
	var thief: EnemyBase = _enemy(arena, "thief", Vector2(10.5, 10.5))
	await wait_physics_frames(2)
	pickups.clear()
	pickups.set_physics_process(false)
	thief.brain.state = ThiefBrain.State.CHASE
	(thief.brain as ThiefBrain).stolen = 5
	thief.take_hit(Cfg.Enemies.THIEF_HP, "dash")
	await wait_physics_frames(2)
	assert_eq(pickups.count(), Cfg.Enemies.THIEF_LOOT + 5)


func test_buried_thief_cannot_be_hit() -> void:
	var arena: Node3D = _arena()
	var thief: EnemyBase = _enemy(arena, "thief", Vector2(10.5, 10.5))
	await wait_physics_frames(2)
	assert_false(thief.take_hit(5, "dash"))
	assert_eq(thief.hp, Cfg.Enemies.THIEF_HP)


func test_bird_hit_knocks_the_player_out_of_the_glide() -> void:
	var arena: Node3D = _arena()
	var player: PlayerBody = _player(arena)
	var bird: EnemyBase = _enemy(arena, "bird", Vector2(24.5, 20.5))
	bird.set_physics_process(false)
	await wait_physics_frames(30)
	input.move = Vector2(0, -1)
	input.jump_pressed = true
	input.jump_held = true
	await wait_physics_frames(20)
	input.jump_pressed = true
	await wait_physics_frames(3)
	assert_eq(player.motor.state, PlayerMotor.State.GLIDE)
	watch_signals(EventBus)
	bird.set_physics_process(true)
	var bird_brain: BirdBrain = bird.brain as BirdBrain
	bird.global_position = player.global_position + Vector3(0.0, 0.0, -4.0)
	bird_brain.state = BirdBrain.State.DIVE
	for _i: int in 30:
		bird_brain.dive_target = player.global_position
		await wait_physics_frames(1)
	assert_signal_emitted(EventBus, "glide_ended")
	assert_signal_emit_count(EventBus, "hurt", 1)


func test_twenty_enemies_keep_the_physics_step_light() -> void:
	Debug.set_arg("count", "20")
	var arena: Node3D = _arena()
	await wait_physics_frames(60)
	var enemies: Array[Node] = get_tree().get_nodes_in_group(EnemyBase.GROUP)
	assert_eq(enemies.size(), 20)
	# The median, so one slow frame of a busy machine does not fail the test.
	var steps: Array[float] = []
	# The monitor keeps the worst step of about the last second, so it takes several
	# seconds of samples for the median to skip a hiccup of the machine.
	for _i: int in 300:
		await wait_physics_frames(1)
		steps.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
	steps.sort()
	var median_ms: float = steps[steps.size() / 2] * 1000.0
	gut.p("20 enemies: median physics step %.2f ms (frame budget 16.6)" % median_ms)
	assert_lt(median_ms, 12.0)
	assert_not_null(arena)
