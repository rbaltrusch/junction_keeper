extends Node2D

@export var size: Vector2i = Vector2i(640, 360)

@onready var world = %World
@onready var camera = $Camera

func _ready() -> void:
	world.train_crashed.connect(func(train1, train2):
		var shake_intensity = clamp(max(abs(train1.speed), abs(train2.speed)), 0.1, 2)
		if not camera.is_shaking():
			print("starting shake ", shake_intensity, "train_speeds", train1.speed, " ", train2.speed)
			camera.shake_screen(shake_intensity)
	)

	camera.size = size
