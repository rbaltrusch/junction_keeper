extends Popup

@onready var hover_sound = $HoverSound
@onready var win_sound = $WinSound

var keep_playing: bool = false

func _on_ok_button_pressed() -> void:
	keep_playing = false
	hide()

func _on_keep_playing_button_pressed() -> void:
	keep_playing = true
	hide()

func _on_keep_playing_button_mouse_entered() -> void:
	hover_sound.play()

func _on_ok_button_mouse_entered() -> void:
	hover_sound.play()

func _on_about_to_popup() -> void:
	if not keep_playing:
		win_sound.play()

func _on_visibility_changed() -> void:
	if self.visible and keep_playing:
		self.visible = false
		return

	if self.visible:
		win_sound.play()
