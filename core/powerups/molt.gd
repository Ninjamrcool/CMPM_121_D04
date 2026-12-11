class_name Molt
extends Powerup

const TICKS := 20


func kind() -> String:
	return "molt"


func apply(session: Session) -> void:
	session.ghost_ticks_left = TICKS
