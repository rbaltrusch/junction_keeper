extends HBoxContainer

var PointDeltaEffectLabelContainer = preload("res://components/point_delta_effect_label.tscn")

@onready var world = $"../../.."
@onready var label = $ScoreLabel
@onready var canvas = $"../../../EffectsLayer"

func _ready():
	world.updated_score.connect(_on_updated_score)

func _on_updated_score(score, increase):
	label.text = "Score: %s" % floor(score)

	var point_delta_label_container = PointDeltaEffectLabelContainer.instantiate()
	var label_spawn_offset = Vector2(17 + 33 * randf(), 17 + 33 * randf()) # HACK
	point_delta_label_container.global_position = label.global_position + label_spawn_offset
	canvas.add_child(point_delta_label_container)
	point_delta_label_container.update_text(increase)
