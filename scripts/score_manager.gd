extends RefCounted

signal updated_score(score, increase)

var score: int = 0

const POINTS_PER_TILE = 10
var point_loss_on_crash = -75

func train_arrived(path_data: PathData) -> void:
	var points = floor(POINTS_PER_TILE * (path_data.path.size() ** 1.5 / path_data.time_taken))
	if points == 0:
		return
	score += points
	updated_score.emit(score, points)

func train_collided() -> void:
	score -= abs(point_loss_on_crash)
	updated_score.emit(score, -abs(point_loss_on_crash))
