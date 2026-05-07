extends Control

signal updated_score(score, increase)

@onready var world = %World
@onready var speed_label = $CanvasLayer/SpeedLabel

func _ready() -> void:
	world.updated_score.connect(updated_score.emit)
	world.speed_updated.connect(func(speed):
		speed_label.text = ("Speed: %d" % speed) if speed == round(speed) else ("Speed: %.2f" % speed)
	)
