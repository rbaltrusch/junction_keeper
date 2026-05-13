extends DirectionalLight2D

@onready var animation = $AnimationPlayer

const MAX_DAY_LENGTH_SECONDS = 10000

func rise(day_length_seconds):
	var seconds = clamp(day_length_seconds, 1.0 / MAX_DAY_LENGTH_SECONDS, MAX_DAY_LENGTH_SECONDS)
	var custom_speed = 1.0 / seconds
	print("custom speed ", custom_speed)
	animation.play("sun_cross", -1, custom_speed)
