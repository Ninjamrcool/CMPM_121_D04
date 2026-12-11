extends "res://tests/test_case.gd"


func test_mushroom_sheds_segments() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)

	Mushroom.new().apply(session)

	assert_eq(session.dragon.body.size(), 2)


func test_mushroom_stops_at_minimum_length() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)

	Mushroom.new().apply(session)
	Mushroom.new().apply(session)

	assert_eq(session.dragon.body.size(), 2)


func test_dew_doubles_the_next_slug() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	Dew.new().apply(session)

	session.food_location = Vector2i(6, 5)
	session.dragon.turn(Vector2i(1, 0))
	session.tick()

	assert_eq(session.score, 2)
	assert_eq(session.double_points_left, 2)


func test_molt_lets_the_centipede_pass_through_itself() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	Molt.new().apply(session)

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
	assert_eq(session.game_over, false)


func test_session_applies_a_powerup_it_moves_onto() -> void:
	var session := Session.new(Board.bordered(Vector2i(10, 10)), 121)
	session.powerup = Dew.new()
	session.powerup_location = Vector2i(6, 5)

	session.dragon.turn(Vector2i(1, 0))
	session.tick()

	assert_eq(session.double_points_left, 3)
	assert_eq(session.powerup, null)


func test_every_registered_powerup_fits_the_interface() -> void:
	for powerup_class in Session.powerup_classes:
		var p = powerup_class.new()

		assert_true(p is Powerup)
		assert_true(p.kind() != "")
