extends Camera2D

const BASE_SCREEN_SIZE = Vector2i(640, 360)

@export var starting_shake_intensity: float = 0.5
@export var size: Vector2i = BASE_SCREEN_SIZE:
	set(value):
		position = 1.0 * value / 2
		initial_position = position
		zoom = Vector2(BASE_SCREEN_SIZE.x * 1.0 / value.x, BASE_SCREEN_SIZE.y * 1.0 / value.y)

const PIXELS_PER_SHAKE_INTENSITY = 10
const ROTATION_DEGREES_PER_SHAKE_INTENSITY = 2
const MAX_REPEATS = 5
var REPEAT_INTENSITY_LEVEL = 1.0 / MAX_REPEATS

var shake_intensity: float = 0
var shake_vector: Vector2 = Vector2.ZERO
var _previous_cycle_offset_factor: float = 0
var _previous_cycle_rotation: float = 0

var initial_position := Vector2.ZERO
var initial_rotation: float = 0

# exported so animation can set it
@export var internal_anim_completion_factor: float = 0:
	set(value):
		var angle_rad = value * 2 * PI
		var offset_factor = sin(angle_rad) * PIXELS_PER_SHAKE_INTENSITY * shake_intensity
		var factor = offset_factor - _previous_cycle_offset_factor
		_previous_cycle_offset_factor = offset_factor
		position += factor * shake_vector

		var rotation_ = sin(angle_rad / 2) * ROTATION_DEGREES_PER_SHAKE_INTENSITY * shake_intensity
		var rotation_delta_degrees = rotation_ - _previous_cycle_rotation
		_previous_cycle_rotation = rotation_
		rotation += deg_to_rad(rotation_delta_degrees)
		print("value ", value, " angle ", angle_rad, " factor ", factor, " rotationdelta ", deg_to_rad(rotation_delta_degrees), " rotation ", rotation)

@onready var animation = $AnimationPlayer

func _ready() -> void:
	initial_position = position
	initial_rotation = rotation

func set_zoom_level(zoom_level: float) -> void:
	zoom = Vector2(zoom_level, zoom_level)

func is_shaking() -> bool:
	return animation.is_playing()

# intensity between 0 and 1
func shake_screen(intensity: float) -> void:
	if is_shaking():
		if intensity <= shake_intensity:
			print("Not shaking due to smaller intensity", intensity, " < ", shake_intensity)
			return
		animation.animation_finished.disconnect(_on_animation_finished)
		animation.stop()

	reset_animation()
	print("intensity ", intensity)
	shake_intensity = intensity
	shake_vector = Vector2.from_angle(2 * PI * randf())

	if not animation.is_connected("animation_finished", _on_animation_finished):
		animation.animation_finished.connect(_on_animation_finished)

	var custom_speed = MAX_REPEATS * intensity
	animation.play("shake", -1, custom_speed)
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shake"):
		#print("shake")
		shake_screen(starting_shake_intensity)
	elif event.is_action_pressed("increase_shake_intensity"):
		starting_shake_intensity += 0.2
		#print("shake intensity set to ", starting_shake_intensity)
	elif event.is_action_pressed("decrease_shake_intensity"):
		starting_shake_intensity = clamp(starting_shake_intensity - 0.2, 0.1, INF)
		#print("shake intensity set to ", starting_shake_intensity)

	elif event.is_action_pressed("zoom_in"):
		zoom += Vector2(0.1, 0.1)
	elif event.is_action_pressed("zoom_out"):
		zoom -= Vector2(0.1, 0.1)


func _on_animation_finished(_anim_name):
	print("finished ", _anim_name, "intensity", shake_intensity, " threshold: ", REPEAT_INTENSITY_LEVEL * 2, shake_intensity >= (REPEAT_INTENSITY_LEVEL * 2))
	if shake_intensity >= (REPEAT_INTENSITY_LEVEL * 2):
		print("new intensity ", shake_intensity - REPEAT_INTENSITY_LEVEL, REPEAT_INTENSITY_LEVEL)
		shake_screen(shake_intensity - REPEAT_INTENSITY_LEVEL)
	else:
		reset_animation()

func reset_animation():
	position = initial_position
	rotation = initial_rotation
	shake_intensity = 0
