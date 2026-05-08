extends Node2D

@onready var world = %World
@onready var complete_level_popup = $CompleteLevelPopup
@onready var objective_popup = $Objective
@onready var gui = $Gui

const TARGET_SCORE = 200  # TODO should also apply to objective popup

func _ready() -> void:
	get_tree().paused = true
	objective_popup.add_to_group("objective")
	world.updated_score.connect(func(score, increase):
		if score >= TARGET_SCORE:
			complete_level()
	)

func complete_level() -> void:
	complete_level_popup.popup_centered()

func _on_complete_level_popup_popup_hide() -> void:
	if complete_level_popup.keep_playing:
		return
	get_tree().change_scene_to_file("res://scenes/level_select_menu.tscn")

func _on_level_1_objective_popup_hide() -> void:
	get_tree().paused = gui.showing_pause_menu

func _on_level_1_objective_about_to_popup() -> void:
	get_tree().paused = true
