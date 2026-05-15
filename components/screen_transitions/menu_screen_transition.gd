extends Node2D

signal finished

const Particle = preload("res://components/screen_transitions/menu_screen_transition_particle.tscn")

@export var duration_seconds: float = 0.5

@onready var timer: Timer = $Timer

const SCREEN_SIZE = Vector2i(640, 360)
const STEP = 32

func _ready() -> void:
	timer.wait_time = duration_seconds
	for x in range(0, SCREEN_SIZE.x + 1, STEP):
		for y in range(0, SCREEN_SIZE.y + 1, STEP):
			var particle = Particle.instantiate()
			particle.position = Vector2(x, y)
			particle.lifetime = duration_seconds
			particle.one_shot = true
			particle.emitting = true
			add_child(particle)
			#if x == 0 and y == 0:
				#particle.finished.connect(finished.emit)
			#particle.finished.connect(particle.queue_free)
	timer.start()
	timer.timeout.connect(finished.emit)
