extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10), 121)
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10), 121)
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_food_never_spawns_inside_solid_cell_or_dragon() -> void:
	var test_seed: int = 0
	while test_seed < 1000:
		var session := Session.new(Vector2i(10, 10), test_seed)
		assert_true(not session.board.is_solid(session.food_location))
		assert_true(not session.dragon.body.has(session.food_location))
		test_seed += 1


func test_eating_food_increases_dragon_size() -> void:
	var session := Session.new(Vector2i(10, 10), 121)
	session.food_location = Vector2i(6, 5)
	var old_dragon_size := session.dragon.body.size()
	session.tick()
	assert_eq(old_dragon_size + 1, session.dragon.body.size())
