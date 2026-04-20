extends Node2D

var fullscreened: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN

func _process(delta: float):
	if Input.is_action_just_pressed("fullscreen_toggle"):
		fullscreened = not fullscreened
		var mode = DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreened else DisplayServer.WINDOW_MODE_WINDOWED
		DisplayServer.window_set_mode(mode)
