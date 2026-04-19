extends Node2D

@onready var music = $Music

func update_music_speed(speed: float):
	music.pitch_scale = speed
