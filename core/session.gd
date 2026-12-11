## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

const FIRST_TARGET := 3
const TARGET_STEP := 2

var board: Board
var dragon: Dragon
var food_location: Vector2i
var game_over: bool
var score: int

var level := 0
var slugs_this_level: int
var level_complete: bool

var session_seed: int
var _random_number_generator: RandomNumberGenerator


func _init(init_board: Board, init_seed: int) -> void:
	session_seed = init_seed
	_random_number_generator = RandomNumberGenerator.new()
	_random_number_generator.seed = session_seed

	board = init_board
	dragon = Dragon.new(board.size)
	game_over = false
	score = 0
	slugs_this_level = 0
	level_complete = false
	_scatter_food()


func slug_target() -> int:
	return FIRST_TARGET + TARGET_STEP * level


func next_level(new_board: Board) -> void:
	board = new_board
	level += 1
	dragon = Dragon.new(board.size)
	slugs_this_level = 0
	level_complete = false
	_scatter_food()


func _scatter_food() -> void:
	var attempts: int = 0
	while attempts < 1000:
		var x := _random_number_generator.randi() % board.size.x
		var y := _random_number_generator.randi() % board.size.y
		var cell := Vector2i(x, y)
		if !board.is_solid(cell) and !dragon.body.has(cell):
			food_location = cell
			return
		attempts += 1

	push_error("Unable to find a suitable food cell after 1000 attempts")


func _check_game_over() -> bool:
	var dragon_head_position = dragon.body[0]
	if board.is_solid(dragon_head_position):
		game_over = true
		return game_over

	for i in dragon.body.size():
		if i == 0:
			continue

		if dragon_head_position == dragon.body[i]:
			game_over = true
			return game_over

	return game_over


func reset() -> void:
	_init(board, session_seed)


func tick() -> void:
	if game_over or level_complete:
		return

	var old_dragon_tail := dragon.body[dragon.body.size() - 1]

	dragon.tick()

	if _check_game_over():
		return

	if dragon.body[0] == food_location:
		dragon.body.push_back(old_dragon_tail)
		score += 1
		slugs_this_level += 1
		if slugs_this_level >= slug_target():
			level_complete = true
		_scatter_food()
