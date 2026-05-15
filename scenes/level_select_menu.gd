extends Control

const ScreenTransition = preload("res://components/screen_transitions/menu_screen_transition.tscn")

@onready var menu_control: CanvasLayer = $CanvasLayer
@onready var hover_sound = $HoverSound

var main_menu: PackedScene

func _ready() -> void:
	main_menu = load("res://scenes/main_menu.tscn")
	AudioController.update_music_speed(1)
	get_tree().paused = false

func _on_level_1_button_pressed() -> void:
	AudioController.fade_out_music(0.5)
	_change_to_scene(
		get_tree().change_scene_to_file.bind("res://scenes/level1.tscn")
	)

func _on_level_2_button_pressed() -> void:
	AudioController.fade_out_music(0.5)
	_change_to_scene(
		get_tree().change_scene_to_file.bind("res://scenes/level2.tscn")
	)

func _on_level_3_button_pressed() -> void:
	AudioController.fade_out_music(0.5)
	_change_to_scene(
		get_tree().change_scene_to_file.bind("res://scenes/level3.tscn")
	)

func _on_back_button_pressed() -> void:
	_change_to_scene(
		get_tree().change_scene_to_packed.bind(main_menu)
	)

func _change_to_scene(scene_loader: Callable):
	var transition = ScreenTransition.instantiate()
	transition.finished.connect(func():
		scene_loader.call()
	)
	menu_control.hide()
	add_child(transition)

func _on_level_1_button_mouse_entered() -> void:
	hover_sound.play()

func _on_level_3_button_mouse_entered() -> void:
	hover_sound.play()

func _on_level_2_button_mouse_entered() -> void:
	hover_sound.play()

func _on_back_button_mouse_entered() -> void:
	hover_sound.play()
