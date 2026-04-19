extends Control

@onready var hover_sound = $HoverSound


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_button_mouse_entered() -> void:
	hover_sound.play()
