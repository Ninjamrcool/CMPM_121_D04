class_name Dew
extends Powerup

const SLUGS := 3


func kind() -> String:
	return "dew"


func apply(session: Session) -> void:
	session.double_points_left = SLUGS
