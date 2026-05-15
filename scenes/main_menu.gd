extends Control

const LevelSelect = preload("res://scenes/level_select_menu.tscn")

@onready var menu_background: Node2D = $MenuBackground
@onready var hover_sound = $HoverSound

func _ready() -> void:
	AudioController.update_music_speed(1)
	get_tree().paused = false

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_select_menu.tscn")

func _on_controls_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/controls_menu.tscn")

func _on_options_button_pressed() -> void:
	pass # Replace with function body.

func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_start_button_mouse_entered() -> void:
	hover_sound.play()

func _on_options_button_mouse_entered() -> void:
	hover_sound.play()

func _on_quit_button_mouse_entered() -> void:
	hover_sound.play()

func _on_controls_button_mouse_entered() -> void:
	hover_sound.play()
