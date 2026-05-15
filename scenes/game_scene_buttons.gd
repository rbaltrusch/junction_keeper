extends CanvasLayer

signal showing
signal hiding

@onready var hover_sound = $HoverSound

func _on_visibility_changed() -> void:
	get_tree().paused = visible
	if visible:
		showing.emit()
	else:
		hiding.emit()

func _on_back_button_pressed() -> void:
	hide()

func _on_retry_button_pressed() -> void:
	get_tree().reload_current_scene()

func _on_show_objective_button_pressed() -> void:
	var objective_popup = get_tree().get_first_node_in_group("objective")
	objective_popup.show()

func _on_quit_button_pressed() -> void:
	AudioController.play_main_menu_music()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_retry_button_mouse_entered() -> void:
	hover_sound.play()

func _on_quit_button_mouse_entered() -> void:
	hover_sound.play()

func _on_back_button_mouse_entered() -> void:
	hover_sound.play()

func _on_show_objective_button_mouse_entered() -> void:
	hover_sound.play()
