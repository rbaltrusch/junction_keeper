extends Control

const ScreenTransition = preload("res://components/screen_transitions/menu_screen_transition.tscn")

@onready var menu_control: CanvasLayer = $MenuControl
@onready var hover_sound = $HoverSound

var main_menu: PackedScene

func _ready():
	main_menu = load("res://scenes/main_menu.tscn")

func _on_button_pressed() -> void:
	_change_to_scene(
		get_tree().change_scene_to_packed.bind(main_menu)
	)

func _on_button_mouse_entered() -> void:
	hover_sound.play()

func _change_to_scene(scene_loader: Callable):
	var transition = ScreenTransition.instantiate()
	transition.finished.connect(func():
		scene_loader.call()
	)
	menu_control.hide()
	add_child(transition)
