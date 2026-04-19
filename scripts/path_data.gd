extends RefCounted
class_name PathData

var time_taken: float
var path: Array[Vector2i]

func _init(time_taken: float, path: Array[Vector2i]):
	self.time_taken = time_taken
	self.path = path
