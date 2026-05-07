extends Area2D

signal hover
signal unhover
signal collided

@onready var train = $".."

func _on_area_entered(_area: Area2D) -> void:
	collided.emit(train)

func _on_mouse_exited() -> void:
	unhover.emit()

func _on_mouse_entered() -> void:
	hover.emit()
