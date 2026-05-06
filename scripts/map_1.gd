extends Node2D

const Train = preload("res://components/train.tscn")
const ScoreManager = preload("res://scripts/score_manager.gd")

signal updated_score(score, increase)
signal train_crashed(train)

@export var initial_amount_of_trains: int = 3
@export var can_spawn_more_trains: bool = false
@export var train_spawn_chance_per_second: float = 0.0
@export var replacement_train_spawn_chance_per_second: float = 0.1
@export var speed: float = 1
@export var point_loss_on_crash: int = 75

@onready var tilemap = $"/root/Level/TileMapLayer"
@onready var highlight_map = $HighlightTileMapLayer
@onready var signal_map = $SignalTileMapLayer
@onready var decrease_points_sound = $DecreasePointsSound
@onready var increase_points_sound = $IncreasePointsSound
@onready var brake_sound = $BrakeSound
@onready var arrived_sound = $TrainArrivedSound
@onready var hover_sound = $HoverSound
@onready var start_train_sound = $StartTrainSound
@onready var set_signal_sound = $SetSignalSound
@onready var speed_label = $CanvasLayer/SpeedLabel
@onready var camera = $Camera2D

const TILE_SIZE = 16
const FPS = 60

var score_manager: ScoreManager
var pathfinder: Pathfinder
var trains: Array[Node2D] = []
var station_rails: Array[Vector2i] = []
var speed_modifier: float = 1

class Trajectory:
	var start: Vector2i
	var end: Vector2i

	func _init(start: Vector2i, end: Vector2i):
		self.start = start
		self.end = end


func _find_station_rails() -> void:
	for cell in tilemap.get_used_cells():
		if not tilemap.get_cell_tile_data(cell).get_custom_data("is_station"):
			continue

		var neighbours = [
			cell + Vector2i.RIGHT,
			cell + Vector2i.LEFT,
			cell + Vector2i.UP,
			cell + Vector2i.DOWN
		]
		for neighbour in neighbours:
			var data: TileData = tilemap.get_cell_tile_data(neighbour)
			if data and data.get_custom_data("is_target"):
				station_rails.append(neighbour)

func _create_random_trajectory(start: Vector2i) -> Trajectory:
	#var start = station_rails.pick_random()
	var end = station_rails.pick_random()
	while end == start:
		end = station_rails.pick_random()
	return Trajectory.new(start, end)

func add_train(spawn_point: Vector2i):
	var train = Train.instantiate()
	train.max_speed = speed
	var start = tilemap.map_to_local(spawn_point)
	train.global_position = start
	train.request_path.connect(func(starting_position):
		var start_tile = tilemap.local_to_map(starting_position)
		var trajectory = _create_random_trajectory(start_tile)
		var path = pathfinder.determine_tile_path(trajectory.start, trajectory.end)
		train.update_path(path)
	)
	train.request_final_position.connect(func(pos): train.global_position = tilemap.map_to_local(pos))
	train.request_target_state.connect(func(pos): train.target_state = get_tile_signal_state(pos))
	train.hover.connect(func(path, global_position):
		var substitute: Array[Vector2i] = [tilemap.local_to_map(global_position)]
		highlight_path(path if path else substitute)
		hover_sound.play()
	)
	train.unhover.connect(func(path): highlight_map.clear())
	train.reached_target.connect(func(path_data):
		score_manager.train_arrived(path_data)
		#brake_sound.play()
		arrived_sound.play()
	)
	#train.reached_target.connect(func(): brake_sound.play())
	#train.reached_target.connect(func(): arrived_sound.play())
	train.reached_max_speed.connect($TrainMaxSpeedSound.play)
	train.started_braking.connect(brake_sound.play)
	train.started.connect(start_train_sound.play)
	train.collided.connect(func(train, train2):
		print("world collided handler")
		score_manager.train_collided()
		trains.remove_at(trains.find(train))
		train_crashed.emit(train)
		var shake_intensity = clamp(max(train.speed, train2.speed), 0.1, 2)
		print("starting shake ", shake_intensity, "train_speeds", train.speed, " ", train2.speed)
		if not camera.is_shaking():
			camera.shake_screen(shake_intensity)
	)
	trains.append(train)
	train.z_index = 1
	add_child(train)

func pick_spawn_points(amount: int) -> Array[Vector2i]:
	var targetted_station_rails = trains.filter(func(x): return x.path.size() > 0).map(func(x): return x.path[x.path.size() - 1])
	var copy = station_rails.filter(func(x): return targetted_station_rails.find(x) == -1)
	if copy.size() < amount:
		station_rails.slice(0, amount)

	copy.shuffle()
	return copy.slice(0, amount)

func _ready() -> void:
	update_speed_label()
	score_manager = ScoreManager.new()
	score_manager.point_loss_on_crash = point_loss_on_crash
	score_manager.updated_score.connect(updated_score.emit)
	score_manager.updated_score.connect(func(score, increase):
		var sound = decrease_points_sound if increase < 0 else increase_points_sound
		sound.play()
	)
	_find_station_rails()
	print(station_rails)
	print("---")
	pathfinder = Pathfinder.new(tilemap)
	for spawn_point in pick_spawn_points(initial_amount_of_trains):
		add_train(spawn_point)

func _process(delta):
	if can_spawn_more_trains and train_spawn_chance_per_second / FPS > randf():
		var spawn_point = pick_spawn_points(1)[0]
		add_train(spawn_point)

	if trains.size() < initial_amount_of_trains and replacement_train_spawn_chance_per_second / FPS > randf():
		var spawn_point = pick_spawn_points(1)[0]
		add_train(spawn_point)
		
	if Input.is_action_just_pressed("speed_up"):
		speed_modifier = clamp(speed_modifier + 0.25, 1, 4)
		AudioController.update_music_speed(speed_modifier)
		for train in trains: train.max_speed = speed * speed_modifier
		for train in trains: train.forward_acceleration = speed * speed_modifier
		update_speed_label()

	elif Input.is_action_just_pressed("slow_down"):
		speed_modifier = clamp(speed_modifier - 0.25, 1, 4)
		AudioController.update_music_speed(speed_modifier)
		for train in trains: train.max_speed = speed * speed_modifier
		for train in trains: train.forward_acceleration = speed * speed_modifier
		update_speed_label()

	elif Input.is_action_just_pressed("back_to_main_menu"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return

func update_speed_label():
	var effective_speed = speed * speed_modifier
	speed_label.text = ("Speed: %d" % effective_speed) if effective_speed == round(effective_speed) else ("Speed: %.2f" % effective_speed)

const ATLAS_HIGHLIGHT = Vector2i(0, 5)
const ATLAS_STOP = Vector2i(2, 5)
const ATLAS_REVERSE = Vector2i(1, 5)
const ATLAS_REMOVE = Vector2i(-1, -1)

func get_tile_signal_state(cell: Vector2i) -> SignalState.SignalState:
	var data = signal_map.get_cell_atlas_coords(cell)
	match data:
		ATLAS_STOP:
			return SignalState.SignalState.STOP
		ATLAS_REVERSE:
			return SignalState.SignalState.REVERSE
		_:
			return SignalState.SignalState.NORMAL

func _unhandled_input(event):
	var click = event is InputEventMouseButton and event.pressed and "button_index" in event
	if not click:
		return

	match event.button_index:
		MOUSE_BUTTON_LEFT:
			cycle_signal()
			set_signal_sound.play()
		MOUSE_BUTTON_RIGHT:
			remove_signal()
			set_signal_sound.play()

func remove_signal():
	var mouse_pos = get_global_mouse_position()
	var cell = tilemap.local_to_map(to_local(mouse_pos))
	if not tilemap.get_cell_tile_data(cell):
		return
	signal_map.set_cell(cell, tilemap.get_cell_source_id(cell), ATLAS_REMOVE)

func cycle_signal():
	var mouse_pos = get_global_mouse_position()
	var cell = tilemap.local_to_map(to_local(mouse_pos))
	if not tilemap.get_cell_tile_data(cell):
		return

	var data = signal_map.get_cell_tile_data(cell)
	var state = (
		ATLAS_STOP if not data else ATLAS_REVERSE
		if signal_map.get_cell_atlas_coords(cell) == ATLAS_STOP
		else ATLAS_REMOVE
	)
	signal_map.set_cell(cell, tilemap.get_cell_source_id(cell), state)

func highlight_path(tile_path: Array[Vector2i]):
	highlight_map.clear()
	for cell in tile_path:
		highlight_map.set_cell(cell, tilemap.get_cell_source_id(cell), ATLAS_HIGHLIGHT)
