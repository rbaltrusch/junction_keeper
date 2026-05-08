extends Node2D

@onready var world = $World
@onready var timer_label_container = $TimerLabelContainer
@onready var complete_level_popup = $CompleteLevelPopup
@onready var objective_popup = $Objective
@onready var gui = $Gui

const TARGET_SCORE = 500  # TODO should also apply to objective popup
const TIME_LIMIT_SECONDS = 300

var level_time: float = 0.0

var won: bool = false
var lost: bool = false

func _ready() -> void:
	get_tree().paused = true
	objective_popup.add_to_group("objective")
	world.updated_score.connect(func(score, increase):
		if score >= TARGET_SCORE and level_time <= TIME_LIMIT_SECONDS:
			complete_level()
	)

	# removed hard lose condition on train crash because it was unfun
	#world.train_crashed.connect(func(train): lose_level())

func _process(delta: float) -> void:
	level_time += delta
	timer_label_container.update_time(TIME_LIMIT_SECONDS - level_time)
	if level_time > TIME_LIMIT_SECONDS:
		lose_level()

func lose_level() -> void:
	if won:
		return
	lost = true
	$LoseLevelPopup.show()

func complete_level() -> void:
	if lost:
		return
	won = true
	complete_level_popup.popup_centered()

func _on_complete_level_popup_popup_hide() -> void:
	if complete_level_popup.keep_playing:
		return
	get_tree().change_scene_to_file("res://scenes/level_select_menu.tscn")

func _on_level_3_objective_popup_hide() -> void:
	get_tree().paused = gui.showing_pause_menu

func _on_level_3_objective_about_to_popup() -> void:
	get_tree().paused = true

func _on_lose_level_popup_popup_hide() -> void:
	get_tree().change_scene_to_file("res://scenes/level_select_menu.tscn")
