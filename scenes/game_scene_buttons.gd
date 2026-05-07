extends CanvasLayer

@onready var hover_sound = $HoverSound

func _on_retry_button_pressed() -> void:
	get_tree().reload_current_scene()

func _on_quit_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_pause_button_pressed() -> void:
	get_tree().paused = not get_tree().paused

func _on_retry_button_mouse_entered() -> void:
	hover_sound.play()

func _on_quit_button_mouse_entered() -> void:
	hover_sound.play()

func _on_pause_button_mouse_entered() -> void:
	hover_sound.play()
