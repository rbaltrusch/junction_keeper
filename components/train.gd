extends RigidBody2D

enum State {WAITING, NEED_PATH, EN_ROUTE}
enum Direction {FORWARD, BACKWARD}

signal request_path(global_position)
signal request_final_position(global_position)
signal reached_target(path_data)
signal collided(train, train2)
signal started
signal started_braking
signal reached_max_speed
signal request_target_state(tile_position)
signal hover(path, global_position)
signal unhover(path, global_position)

var destroyed: bool = false

var path_index = 0
var path: Array[Vector2i] = []
var state := State.NEED_PATH
var start_time: float

var forward_acceleration: float = 1
var backward_acceleration: float:
	get: return forward_acceleration * - 0.3

var speed = 0
var direction := Direction.FORWARD
var target_state = SignalState.SignalState.NORMAL
var max_speed: float = 0
var min_speed: float:
	get: return - max_speed / 2

@onready var wait_timer = $WaitTimer
@onready var animation = $AnimationPlayer
@onready var sprite = $Sprite2D

const TILE_SIZE = 16
const TILE_LATCHON_THRESHOLD = 0.1
const TILE_OFFSET = Vector2(0.5, 0.5)

static func now() -> float:
	return Time.get_ticks_msec() / 1000

func _ready() -> void:
	wait_timer.timeout.connect(func(): state = State.NEED_PATH)

func _process(delta: float) -> void:
	if state == State.WAITING:
		return

	if state == State.NEED_PATH:
		request_path.emit(global_position)
		if path.size() > 0:
			var target_pos = (Vector2(path[path.size() - 1]) + TILE_OFFSET) * TILE_SIZE

	if state == State.EN_ROUTE:
		follow_path(delta)
		flip_sprite_if_needed()

func follow_path(delta):
	if path.size() == 0:
		state = State.NEED_PATH
		return

	if path_index == 0 and direction == Direction.BACKWARD:
		direction = Direction.FORWARD
		state = State.WAITING
		speed = 0
		path = []
		wait_timer.start()
		return

	# reached target
	if path_index >= path.size():
		if destroyed:
			return
		request_final_position.emit(path[path.size() - 1])
		reached_target.emit(PathData.new(now() - start_time, path))
		state = State.WAITING
		speed = 0
		path = []
		wait_timer.start()
		return

	var target = Vector2(path[path_index]) + TILE_OFFSET
	var old_target_state = target_state
	request_target_state.emit(target)
	if target_state != old_target_state and target_state == SignalState.SignalState.REVERSE:
		direction = Direction.BACKWARD if direction == Direction.FORWARD else Direction.FORWARD

	var acceleration = forward_acceleration if direction == Direction.FORWARD else backward_acceleration
	var min_speed = self.min_speed
	if target_state == SignalState.SignalState.STOP:
		min_speed = 0
		acceleration = backward_acceleration * 2

	#if target_state != 0:
		#print(target_state, " ", speed, " ", min_speed, " ", max_speed, " ", acceleration, " ", clamp(speed + acceleration * delta, min_speed, max_speed))
	var new_speed = clamp(speed + acceleration * delta, min_speed, max_speed)
	if target_state != old_target_state and new_speed < speed and direction == Direction.FORWARD:
		started_braking.emit()
	speed = new_speed
	if speed == max_speed and speed != new_speed:
		reached_max_speed.emit()

	var tile_pos = global_position / TILE_SIZE
	var dir = (target - tile_pos).normalized()
	tile_pos += dir * abs(speed) * delta
	global_position = tile_pos * TILE_SIZE
	#print(path_index, " ", Vector2(path[path_index]), "-->", global_position / TILE_SIZE, " ", speed, " ", "forward" if direction == Direction.FORWARD else "backward")

	if tile_pos.distance_to(target) < TILE_LATCHON_THRESHOLD:
		var index_increase = 1 if direction == Direction.FORWARD else -1
		#print("index increase ", path_index + index_increase, " ", index_increase, "new target ", path[clamp(path_index + index_increase, 0, path.size() - 1)])
		path_index += index_increase

func flip_sprite_if_needed():
	if not path:
		return

	var target = (Vector2(path[path.size() - 1]) + TILE_OFFSET) * TILE_SIZE
	var angle = global_position.angle_to(target)
	sprite.flip_h = angle >= 0 #angle >= -PI/2 or angle <= PI/2
	print(self, "train angle to target", angle)

func update_path(new_path: Array[Vector2i]):
	if new_path == path:
		return
	path = new_path
	path_index = 0
	state = State.EN_ROUTE
	start_time = now()
	started.emit()
	target_state = SignalState.SignalState.NORMAL

func _on_area_2d_hover() -> void:
	hover.emit(path, global_position)

func _on_area_2d_unhover() -> void:
	unhover.emit(path)

func _on_area_2d_collided(other) -> void:
	if destroyed:
		return

	destroyed = true
	print("collided")
	collided.emit(self, other)
	animation.play("crash")
