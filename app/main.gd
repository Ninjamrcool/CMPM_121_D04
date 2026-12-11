## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const SEED := 121
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var session: Session
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var food: MeshInstance3D = null
var powerup_view: MeshInstance3D = null
var camera := Camera3D.new()
var stage: Stage
var won := false
var game_over_ui: CanvasLayer
var score_label: Label
var game_over_label: Label
var _clock := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	var first_board: Board = _load_board(0)
	if first_board == null:
		return
	session = Session.new(first_board, SEED)
	_build_stage()
	_draw_dragon()
	_create_food()
	_create_powerup()
	_build_game_over_ui()
	_build_score_ui()


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.dragon.turn(DIRECTIONS[action])

	if session.game_over and event.is_action_pressed("ui_accept"):
		session.reset()

	if won and event.is_action_pressed("ui_accept"):
		var first_board: Board = _load_board(0)
		if first_board == null:
			return
		session = Session.new(first_board, SEED)
		won = false
		_swap_stage()
		camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


func _process(delta: float) -> void:
	_clock += delta
	while _clock >= TICK_SECONDS:
		_clock -= TICK_SECONDS
		session.tick()
		if session.level_complete:
			_advance_level()
		_draw_dragon()
		_update_food()
		_update_powerup()
		_update_game_over_ui()
	_follow(delta)


func _create_food() -> void:
	food = MeshInstance3D.new()
	food.mesh = meshes["bananaSlug"]
	add_child(food)
	_update_food()


func _update_food() -> void:
	food.position = _center(session.food_location)

	# Give the food a random rotation for each new position
	var random = RandomNumberGenerator.new()
	random.seed = session.session_seed + session.dragon.body.size()
	food.rotation.y = (random.randi() % 4) * (PI / 2)


func _create_powerup() -> void:
	powerup_view = MeshInstance3D.new()
	add_child(powerup_view)
	_update_powerup()


func _update_powerup() -> void:
	if session.powerup == null:
		powerup_view.visible = false
		return

	powerup_view.visible = true
	powerup_view.mesh = meshes[session.powerup.kind()]
	powerup_view.position = _center(session.powerup_location)


func _update_game_over_ui() -> void:
	score_label.text = "Score: " + str(session.score)
	if won:
		game_over_ui.visible = true
		game_over_label.text = (
			"You win!\nScore: " + str(session.score) + "\nPress space to play again"
		)
	elif session.game_over:
		game_over_ui.visible = true
		game_over_label.text = (
			"Game Over\nScore: " + str(session.score) + "\nPress space to restart"
		)
	else:
		game_over_ui.visible = false


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	_swap_stage()
	add_child(camera)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


func _swap_stage() -> void:
	if stage != null:
		remove_child(stage)
		stage.queue_free()

	stage = Stage.new(session.board.tiles, meshes)
	add_child(stage)


func _load_board(index: int) -> Board:
	var level := Level.from_file(Level.all_paths()[index])
	if level.error != "":
		push_error(level.error)
		return null
	return level.board


func _advance_level() -> void:
	var paths := Level.all_paths()
	var next_index := session.level + 1
	if next_index >= paths.size():
		won = true
		return

	var next_board: Board = _load_board(next_index)
	if next_board == null:
		return

	session.next_level(next_board)
	_swap_stage()
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


func _build_game_over_ui() -> void:
	game_over_ui = CanvasLayer.new()
	game_over_ui.visible = false

	var container: CenterContainer = CenterContainer.new()
	container.set_anchors_preset(Control.PRESET_FULL_RECT)

	game_over_label = Label.new()
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 70)
	game_over_label.text = "Game Over\nPress space to restart"

	game_over_ui.add_child(container)
	container.add_child(game_over_label)
	add_child(game_over_ui)


func _build_score_ui() -> void:
	var score_ui := CanvasLayer.new()
	score_label = Label.new()
	score_label.add_theme_font_size_override("font_size", 40)
	score_ui.add_child(score_label)
	add_child(score_ui)


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)
