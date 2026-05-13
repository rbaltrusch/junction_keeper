extends Area2D

const Wind = preload("res://components/wind_gust.gd")

@onready var animation = $AnimatedSprite2D

@export var minimum_sway_threshold: float = 200

var wind_speed_applying: float = 0

func enter_gust_of_wind(wind: Wind):
	var initial_wind_speed_applying = wind_speed_applying
	wind_speed_applying += wind.speed
	animation.speed_scale = wind_speed_applying
	if initial_wind_speed_applying < minimum_sway_threshold and wind_speed_applying > minimum_sway_threshold:
		animation.play("enter_wind")  # only play enter animation if this is first simultaneous wind

func exit_gust_of_wind(wind: Wind):
	var initial_wind_speed_applying = wind_speed_applying
	wind_speed_applying -= wind.speed
	if wind_speed_applying >= minimum_sway_threshold:
		return  # some other wind is still applying

	if initial_wind_speed_applying < minimum_sway_threshold:
		return  # initial wind way too weak to sway forward, so shouldn't sway back either

	animation.speed_scale = 1
	animation.play("exit_wind")
