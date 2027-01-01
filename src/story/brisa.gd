class_name Brisa
extends Node3D
## Brisa in the hangar. The step she is on comes from the flags, so loading picks
## it up: brisa_met, then brisa_glide_seen, then brisa_choice.

signal decided(choice: String)
signal page_done

enum Step { WAITING, TALKING, DONE }

var intro: Array[String] = []  ## bubbles, set before adding it to the tree
var farewell: Array[String] = []
var choice_title: String = ""
var choice_options: Array[String] = []

var step: Step = Step.WAITING

var _player: PlayerBody = null
var _camera: OrbitCamera = null
var _choice: ChoiceScreen = null
var _bubble: Label3D = Label3D.new()
var _body: Node3D = Node3D.new()
var _cubes: Array[MeshInstance3D] = []
var _age: float = 0.0
var _left: float = 0.0  ## of the bubble page on screen


func setup(player: PlayerBody, camera: OrbitCamera) -> void:
	_player = player
	_camera = camera


func _ready() -> void:
	_build()
	EventBus.glide_started.connect(_on_glide_started)


func _process(delta: float) -> void:
	_age += delta
	if step == Step.DONE:
		return
	for i: int in _cubes.size():
		_cubes[i].position.y += sin(_age * Cfg.Story.BOB_SPEED + i) * Cfg.Story.BOB * delta


func _physics_process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			page_done.emit()
	if step != Step.WAITING or _player == null:
		return
	var distance: float = _player.global_position.distance_to(global_position)
	if not Game.has_flag("brisa_met"):
		if distance <= Cfg.Story.BRISA_RADIUS:
			_talk_intro()
	elif Game.has_flag("brisa_glide_seen") and distance <= Cfg.Story.BRISA_RETURN_RADIUS:
		if _player.motor.state == PlayerMotor.State.GROUND:
			_talk_farewell()


func _on_glide_started() -> void:
	if Game.has_flag("brisa_met"):
		Game.set_flag("brisa_glide_seen")


func _talk_intro() -> void:
	step = Step.TALKING
	_hold_player()
	for i: int in intro.size():
		await _say(intro[i], i < intro.size() - 1)
	Game.set_flag("brisa_met")
	Game.set_flag("glider_unlocked")
	EventBus.story.emit("glider_unlocked")
	_release_player()
	step = Step.WAITING


func _talk_farewell() -> void:
	step = Step.TALKING
	_hold_player()
	await _say(farewell[0], true)
	await _say(farewell[1], false)
	await _break_apart()
	_choice.open()
	var index: int = await _choice.chosen
	step = Step.DONE
	_release_player()
	decided.emit("use" if index == 0 else "keep")
	queue_free()


## Waits stop while the tree is paused.
func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


## Shows the line page by page. `more` marks that another line follows.
func _say(line: String, more: bool) -> void:
	var pages: Array[String] = Reading.pages(line)
	for i: int in pages.size():
		_bubble.text = pages[i]
		var held: bool = Platform.holds_dialogs()
		if held or more or i < pages.size() - 1:
			_bubble.text += "\n" + NextPrompt.text()
		_left = INF if held else Reading.read_time(pages[i], Cfg.Story.BUBBLE_TIME)
		await page_done
	_bubble.text = ""


## She holds the player still, so a tap anywhere moves on.
func _input(event: InputEvent) -> void:
	if _left <= 0.0 or get_tree().paused:
		return
	if NextPrompt.pressed(event, get_viewport().get_visible_rect()):
		get_viewport().set_input_as_handled()
		_left = 0.0
		page_done.emit()


func _hold_player() -> void:
	_player.control_locked = true
	_camera.focus_on(global_position, Cfg.Story.FOCUS_TIME)


func _release_player() -> void:
	_player.control_locked = false
	_camera.release()


## The rest of her turns into cubes: 12 parts floating in a circle.
func _break_apart() -> void:
	_body.visible = false
	for cube: MeshInstance3D in _cubes:
		cube.queue_free()
	_cubes.clear()
	var tween: Tween = create_tween().set_parallel()
	for i: int in Cfg.Story.BRISA_PARTS:
		var cube: MeshInstance3D = _cube(Cfg.Bag.BRISA_COLOR)
		var angle: float = TAU * i / Cfg.Story.BRISA_PARTS
		var target: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * Cfg.Story.CIRCLE_RADIUS
		tween.tween_property(cube, "position", target, Cfg.Story.BREAK_TIME)
	await _wait(Cfg.Story.BREAK_TIME)


func _cube(color: Color) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3.ONE * Cfg.Story.CUBE_SIZE
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	node.mesh = mesh
	add_child(node)
	return node


func _build() -> void:
	var ball: MeshInstance3D = MeshInstance3D.new()
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = Cfg.Player.RADIUS
	mesh.height = Cfg.Player.RADIUS * 2.0
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Cfg.Story.BRISA_BODY_COLOR
	mesh.material = material
	ball.mesh = mesh
	_body.add_child(ball)
	add_child(_body)
	# A third of her is already purple cubes, a bit apart from one side.
	for i: int in Cfg.Story.BODY_CUBES:
		var cube: MeshInstance3D = _cube(Cfg.Story.BRISA_CUBE_COLOR)
		var angle: float = TAU * i / Cfg.Story.BODY_CUBES
		var side: Vector3 = Vector3(-0.5, sin(angle), cos(angle)).normalized()
		cube.position = side * Cfg.Player.RADIUS * Cfg.Story.CUBE_SPREAD
		_cubes.append(cube)
	_bubble.name = "Bubble"
	_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_bubble.no_depth_test = true
	_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble.width = Cfg.Story.BUBBLE_WIDTH
	_bubble.font_size = Cfg.Story.BUBBLE_FONT_SIZE
	_bubble.pixel_size = Cfg.Story.BUBBLE_PIXEL_SIZE
	_bubble.outline_size = Cfg.Story.BUBBLE_OUTLINE
	_bubble.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_bubble.position = Vector3.UP * Cfg.Story.BUBBLE_HEIGHT
	add_child(_bubble)
	_choice = preload("res://src/ui/choice.tscn").instantiate() as ChoiceScreen
	_choice.title = choice_title
	_choice.options = choice_options
	add_child(_choice)
