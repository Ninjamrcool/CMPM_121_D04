class_name Level
extends RefCounted

const LEGEND := {
	".": "floor",
	"#": "wall",
}

var board: Board
var error: String = ""


static func parse(text: String, level_name: String) -> Level:
	var level := Level.new()
	var rows: Array[String] = []

	for line: String in text.split("\n"):
		var cleaned := line.strip_edges()
		if not cleaned.is_empty():
			rows.append(cleaned)

	if rows.is_empty():
		level.error = "Level '%s' is empty." % level_name
		return level

	var width := rows[0].length()
	var height := rows.size()

	var new_board := Board.new()
	new_board.size = Vector2i(width, height)

	for y in height:
		var row: String = rows[y]

		if row.length() != width:
			level.error = "Level '%s', line %d: rows must be the same width." % [level_name, y + 1]
			return level

		for x in width:
			var character := row.substr(x, 1)

			if not LEGEND.has(character):
				var error_details := [level_name, y + 1, character]
				level.error = "Level '%s', line %d: unknown character '%s'." % error_details
				return level

			new_board.tiles[Vector2i(x, y)] = LEGEND[character]

	level.board = new_board
	return level


static func from_file(path: String) -> Level:
	var text := FileAccess.get_file_as_string(path)

	if text.is_empty():
		var level := Level.new()
		level.error = "Couldn't read level file: %s" % path
		return level

	return parse(text, path.get_file())


static func all_paths() -> Array[String]:
	var paths: Array[String] = []

	for file_name in DirAccess.get_files_at("res://levels"):
		if not file_name.ends_with(".txt"):
			continue

		paths.append("res://levels/" + file_name)

	paths.sort()
	return paths
