extends CanvasLayer

@export var initial_time: int = 180

@onready var label = $TimerLabelContainer/TimeLabel

func _ready() -> void:
	update_time(initial_time)

func update_time(time: float):
	label.text = "Time %.2f" % time if round(time) != time else "Time %d" % round(time)
