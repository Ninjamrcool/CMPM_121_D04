extends "res://tests/test_case.gd"


func test_there_are_at_least_three_levels() -> void:
	assert_true(Level.all_paths().size() >= 3)


func test_every_level_parses() -> void:
	for path in Level.all_paths():
		var level := Level.from_file(path)
		assert_eq(level.error, "")


func test_every_level_starts_clear() -> void:
	for path in Level.all_paths():
		var level := Level.from_file(path)

		if level.board == null:
			continue

		var dragon := Dragon.new(level.board.size)

		for cell in dragon.body:
			assert_eq(level.board.is_solid(cell), false)


func test_parse_builds_the_board() -> void:
	var text := "###\n#.#\n###"
	var level := Level.parse(text, "test")

	assert_eq(level.board.size, Vector2i(3, 3))
	assert_eq(level.board.kind_at(Vector2i(0, 0)), "wall")
	assert_eq(level.board.kind_at(Vector2i(1, 1)), "floor")


func test_ragged_rows_are_rejected() -> void:
	var level := Level.parse("###\n##\n###", "ragged")

	assert_true(not level.error.is_empty())
	assert_eq(level.board, null)
	assert_true(level.error.contains("line 2"))


func test_unknown_character_is_rejected() -> void:
	var level := Level.parse("###\n#x#\n###", "unknown")

	assert_true(not level.error.is_empty())
	assert_eq(level.board, null)
	assert_true(level.error.contains("x"))
