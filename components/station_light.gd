extends PointLight2D

@onready var flicker_timer: Timer = $FlickerTimer
@onready var animation = $AnimationPlayer
@onready var animation_player_2: AnimationPlayer = $AnimationPlayer2

const FLICKER_ENERGY := 0.2
const FLICKER_CHANCE_PER_SECOND := 0.3

var base_energy: float = 0
var additional_energy: float = 0

# to be set by animation
@export var percentage_done: float = 0

func _ready() -> void:
	base_energy = energy
	flicker_timer.timeout.connect(func():
		additional_energy = randf_range(-FLICKER_ENERGY, FLICKER_ENERGY)
		animation_player_2.play("flicker")
		#print("flicker timeout")
	)

func _process(delta: float) -> void:
	if not animation.is_playing() and randf() < FLICKER_CHANCE_PER_SECOND * delta:
		animation.play("flicker")

	var lerped_additional_energy = lerp(0.0, additional_energy, percentage_done)
	energy = base_energy + lerped_additional_energy
	#print("energy ", energy, " target: ", additional_energy, " lerp: ", lerped_additional_energy)
