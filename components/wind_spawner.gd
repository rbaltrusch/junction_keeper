extends Node2D

const Wind = preload("res://components/wind_gust.tscn")

const SCREEN_SIZE_Y := 360

@export var chance_of_wind_gust_per_second: float = 0.016
@export var min_wind_gust_speed: float = 50
@export var max_wind_gust_speed: float = 500
@export var wind_gust_height: int = SCREEN_SIZE_Y
@export var min_wind_gust_width: int = 10
@export var max_wind_gust_width: int = 500
@export var is_debug_mode: bool = false

func spawn_wind():
	var wind = Wind.instantiate()
	wind.speed = randi_range(min_wind_gust_speed, max_wind_gust_speed)
	var wind_gust_width = randi_range(min_wind_gust_width, max_wind_gust_width)
	wind.size = Vector2i(wind_gust_width, wind_gust_height)
	wind.is_debug_mode = is_debug_mode
	add_child(wind)

func _process(delta: float) -> void:
	if randf() < chance_of_wind_gust_per_second * delta:
		spawn_wind()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_wind_debug"):
		is_debug_mode = not is_debug_mode
