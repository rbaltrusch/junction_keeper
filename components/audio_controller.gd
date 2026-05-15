extends Node2D

signal fully_stopped

const MASTER_BUS_NAME = "Master"
const MUSIC_BUS_NAME = "Music"
const SFX_BUS_NAME = "SFX"

@onready var main_menu_music: AudioStreamPlayer = $MainMenuMusic
@onready var level_music: AudioStreamPlayer = $LevelMusic
@onready var passing_train: AudioStreamPlayer = $PassingTrain
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var _music_bus_volume: float = 100:
	set(value):
		set_music_volume(value / 100)

var is_fading: bool = false
var music_speed: float = 1

func _ready() -> void:
	set_master_volume(1.0)

func update_music_speed(speed: float):
	level_music.pitch_scale = speed

func fade_out_music(fade_out_seconds: float):
	is_fading = true
	var custom_speed = 1.0 / fade_out_seconds
	animation_player.play("fade_out_music", -1, custom_speed)

func stop():
	for child in get_children():
		if child is AudioStreamPlayer and child.playing:
			child.stop()
	set_master_volume(1.0)
	set_music_volume(1.0)
	fully_stopped.emit()
	is_fading = false

# volume between 0 and 1
func set_master_volume(volume: float):
	_set_volume(volume, MASTER_BUS_NAME)

# volume between 0 and 1
func set_music_volume(volume: float):
	_set_volume(volume, MUSIC_BUS_NAME)

# volume between 0 and 1
func set_sfx_volume(volume: float):
	_set_volume(volume, SFX_BUS_NAME)

# volume between 0 and 1
func _set_volume(volume: float, bus_name: String):
	var bus_index = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_linear(bus_index, volume)

func play_level_music():
	if is_fading:
		await fully_stopped
	level_music.play()

func play_main_menu_music():
	AudioController.fade_out_music(0.2)
	await fully_stopped
	passing_train.play()
	main_menu_music.play()
