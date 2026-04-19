extends Popup

@onready var hover_sound = $HoverSound
@onready var lose_sound = $LoseSound

func _on_ok_button_pressed() -> void:
	hide()

func _on_ok_button_mouse_entered() -> void:
	hover_sound.play()

func _on_about_to_popup() -> void:
	lose_sound.play()

func _on_visibility_changed() -> void:
	if self.visible:
		lose_sound.play()
