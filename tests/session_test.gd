extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.dragon.turn(Vector2i(1, 0))
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_food_never_spawns_inside_solid_cell_or_dragon() -> void:
	var test_seed: int = 0
	while test_seed < 1000:
		var session := Session.new(Board.bordered(Vector2i(10, 10)), test_seed)
		assert_true(not session.board.is_solid(session.food_location))
		assert_true(not session.dragon.body.has(session.food_location))
		test_seed += 1


func test_eating_food_increases_dragon_size() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.food_location = Vector2i(6, 5)
	session.dragon.turn(Vector2i(1, 0))
	var old_dragon_size := session.dragon.body.size()
	session.tick()
	assert_eq(old_dragon_size + 1, session.dragon.body.size())


func test_hitting_a_wall_triggers_game_over() -> void:
	var session := Session.new(Board.bordered(Vector2i(5, 5)), 121)
	session.dragon.turn(Vector2i(1, 0))
	session.tick()
	assert_eq(session.game_over, false)
	session.tick()
	assert_eq(session.game_over, true)


func test_chasing_tail_is_safe() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.dragon.turn(Vector2i(1, 0))
	session.tick()
	assert_eq(session.game_over, false)

	session.dragon.turn(Vector2i(0, 1))
	session.tick()
	assert_eq(session.game_over, false)

	session.dragon.turn(Vector2i(-1, 0))
	session.tick()
	assert_eq(session.game_over, false)

	session.dragon.turn(Vector2i(0, -1))
	session.tick()
	assert_eq(session.game_over, false)


func test_hitting_tail_triggers_game_over() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.food_location = Vector2i(6, 5)
	session.dragon.turn(Vector2i(1, 0))
	session.tick()
	assert_eq(session.game_over, false)

	session.dragon.turn(Vector2i(0, 1))
	session.tick()
	assert_eq(session.game_over, false)

	session.dragon.turn(Vector2i(-1, 0))
	session.tick()
	assert_eq(session.game_over, false)

	session.dragon.turn(Vector2i(0, -1))
	session.tick()
	assert_eq(session.game_over, true)


func test_nothing_moves_until_first_arrow_input() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(5, 5))

	session.dragon.turn(Vector2i(1, 0))
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_eating_food_increases_score() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.food_location = Vector2i(6, 5)
	session.dragon.turn(Vector2i(1, 0))
	assert_eq(session.score, 0)
	session.tick()
	assert_eq(session.score, 1)


func test_first_level_target_is_three() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	assert_eq(session.slug_target(), 3)


func test_one_slug_does_not_finish_the_first_level() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.food_location = Vector2i(6, 5)
	session.dragon.turn(Vector2i(1, 0))
	session.tick()
	assert_eq(session.level_complete, false)


func test_reaching_the_target_finishes_the_level() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.slugs_this_level = 2
	session.food_location = Vector2i(6, 5)
	session.dragon.turn(Vector2i(1, 0))
	session.tick()
	assert_eq(session.level_complete, true)


func test_next_level_advances_and_keeps_score() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.food_location = Vector2i(6, 5)
	session.dragon.turn(Vector2i(1, 0))
	session.tick()
	session.next_level(Board.bordered(Vector2i(10, 10)))
	assert_eq(session.level, 1)
	assert_eq(session.slug_target(), 5)
	assert_eq(session.score, 1)
	assert_eq(session.level_complete, false)


func test_nothing_moves_while_the_level_is_complete() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.level_complete = true
	session.dragon.turn(Vector2i(1, 0))
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(5, 5))


func test_crash_restart_keeps_the_level() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.next_level(Board.bordered(Vector2i(10, 10)))
	session.reset()
	assert_eq(session.level, 1)
