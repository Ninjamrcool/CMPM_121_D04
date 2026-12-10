## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

var session_seed: int
var board: Board
var dragon: Dragon
var food_location: Vector2i


func _init(grid_size: Vector2i, init_seed: int) -> void:
	session_seed = init_seed
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	_scatter_food()


func _scatter_food() -> void:
	var random = RandomNumberGenerator.new()
	random.seed = session_seed + dragon.body.size()

	var attempts: int = 0
	while attempts < 1000:
		var x := random.randi() % board.size.x
		var y := random.randi() % board.size.y
		var cell := Vector2i(x, y)
		if !board.is_solid(cell) and !dragon.body.has(cell):
			food_location = cell
			return
		attempts += 1

	push_error("Unable to find a suitable food cell after 1000 attempts")


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	var old_dragon_tail := dragon.body[dragon.body.size() - 1]

	dragon.tick()

	if dragon.body[0] == food_location:
		dragon.body.push_back(old_dragon_tail)
		_scatter_food()
