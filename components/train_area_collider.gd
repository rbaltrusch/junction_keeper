extends Area2D

signal hover
signal unhover
signal collided

func _on_area_entered(area: Area2D) -> void:
	collided.emit()

func _on_mouse_exited() -> void:
	unhover.emit()

func _on_mouse_entered() -> void:
	hover.emit()
