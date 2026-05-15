extends Node2D

@onready var point_light_2d: PointLight2D = $PointLight2D

const MouseClickSmoke = preload("res://components/mouse_click_smoke.tscn")

func _process(_delta: float) -> void:
	point_light_2d.global_position = get_viewport().get_mouse_position()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT and event.pressed:
			var effect: GPUParticles2D = MouseClickSmoke.instantiate()
			effect.global_position = event.global_position
			effect.one_shot = true
			effect.emitting = true
			effect.finished.connect(effect.queue_free)
			add_child(effect)
