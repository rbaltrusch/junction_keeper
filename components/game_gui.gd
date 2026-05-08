extends Control

signal updated_score(score, increase)

@onready var world = %World
@onready var speed_label = $CanvasLayer/SpeedLabel
@onready var pause_menu = $PauseMenuContainer

var showing_pause_menu: bool = false

func _ready() -> void:
	world.updated_score.connect(updated_score.emit)
	world.speed_updated.connect(func(speed):
		speed_label.text = ("Speed: %d" % speed) if speed == round(speed) else ("Speed: %.2f" % speed)
	)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_pause_menu"):
		pause_menu.visible = not pause_menu.visible

func _on_pause_menu_container_hiding() -> void:
	showing_pause_menu = false

func _on_pause_menu_container_showing() -> void:
	showing_pause_menu = true
