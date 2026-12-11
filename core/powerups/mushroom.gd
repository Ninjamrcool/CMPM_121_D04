class_name Mushroom
extends Powerup

const SHED := 2
const MIN_LENGTH := 2


func kind() -> String:
	return "mushroom"


func apply(session: Session) -> void:
	for _i in SHED:
		if session.dragon.body.size() <= MIN_LENGTH:
			break

		session.dragon.body.pop_back()
