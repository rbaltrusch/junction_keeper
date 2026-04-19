extends Control

@onready var animation = $AnimationPlayer
@onready var label = $PointDeltaEffectLabel

var RED = Color.from_string("#ac3232", Color.RED)
var GREEN = Color.from_string("#6abe30", Color.GREEN)

var position_offset: Vector2:
	set(value):
		position += value - position_offset
		position_offset = value

func _ready():
	call_deferred("play_anim")

func update_text(point_increase: float) -> void:
	var colour = RED if point_increase < 0 else GREEN
	label.set("theme_override_colors/font_color", colour)
	label.text = "%d" % point_increase

func play_anim():
	move_to_front()
	animation.play("point_increase")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	print("finished anim ", anim_name)
	if anim_name == "point_increase":
		queue_free()


func _on_animation_player_animation_started(anim_name: StringName) -> void:
	print("started anim ", anim_name)
