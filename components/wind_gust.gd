extends Area2D

const SCREEN_SIZE_Y = 360

@onready var collider = $Collider
@onready var debug_rect = $DebugColorRect

var is_debug_mode: bool = false
@export var speed: float = 50
@export var size: Vector2i = Vector2i(10, SCREEN_SIZE_Y)

func _ready() -> void:
	var shape = RectangleShape2D.new()
	shape.size = size
	collider.shape = shape
	collider.position = Vector2i(-size.x, size.y) / 2

	debug_rect.size = size
	debug_rect.position = Vector2i(-size.x, 0)
	debug_rect.visible = is_debug_mode

func _process(delta: float) -> void:
	position.x += speed * delta

func _on_area_entered(area: Area2D) -> void:
	if area.has_method("enter_gust_of_wind"):
		area.enter_gust_of_wind(self)

func _on_area_exited(area: Area2D) -> void:
	if area.has_method("exit_gust_of_wind"):
		area.exit_gust_of_wind(self)
