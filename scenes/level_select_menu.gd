extends Control

@onready var hover_sound = $HoverSound

func _ready() -> void:
	AudioController.update_music_speed(1)
	get_tree().paused = false

func _on_level_1_button_pressed() -> void:
	AudioController.fade_out_music(0.5)
	get_tree().change_scene_to_file("res://scenes/level1.tscn")

func _on_level_2_button_pressed() -> void:
	AudioController.fade_out_music(0.5)
	get_tree().change_scene_to_file("res://scenes/level2.tscn")

func _on_level_3_button_pressed() -> void:
	AudioController.fade_out_music(0.5)
	get_tree().change_scene_to_file("res://scenes/level3.tscn")

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_level_1_button_mouse_entered() -> void:
	hover_sound.play()

func _on_level_3_button_mouse_entered() -> void:
	hover_sound.play()

func _on_level_2_button_mouse_entered() -> void:
	hover_sound.play()

func _on_back_button_mouse_entered() -> void:
	hover_sound.play()
