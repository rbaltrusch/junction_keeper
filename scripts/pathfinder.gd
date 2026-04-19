extends RefCounted
class_name Pathfinder

class Crossroad:
	var horz: int
	var vert: int

	func _init(horz: int, vert: int):
		self.horz = horz
		self.vert = vert

var astar := AStar2D.new()

# Maps tile coordinate -> astar point id
var tile_to_id = {}
var id_to_tile = {}
var crossroads: Dictionary[Vector2i, Crossroad] = {}
var next_id := 1

# ---------------------------------------------------
# BUILD GRAPH FROM TILEMAP
# ---------------------------------------------------
func _init(tilemap : TileMapLayer):
	astar.clear()
	tile_to_id.clear()
	id_to_tile.clear()
	crossroads.clear()
	next_id = 1

	# Step 1: Add nodes for rail tiles only
	for cell in tilemap.get_used_cells():
		#print(cell)
		if not is_rail_tile(tilemap, cell):
			continue

		#print("israil")
		if tilemap.get_cell_tile_data(cell).get_custom_data("is_crossroads"):
			#print("iscrossroad")
			_add_crossroads(tilemap, cell)
		else:
			_add_point(tilemap, cell)

	#print("amount of tiles: ", tile_to_id.size())
	# Step 2: Connect neighboring rail tiles
	for cell in tile_to_id.keys():
		#print("connecting... ", cell)
		if tilemap.get_cell_tile_data(cell).get_custom_data("is_crossroads"):
			#print("iscrossroad")
			_connect_crossroads(tilemap, cell)
		else:
			_connect_point(tilemap, cell)


func _add_point(tilemap: TileMapLayer, cell: Vector2i) -> int:
	var id = next_id
	tile_to_id[cell] = id
	#print("Add tile_to_id ", cell, " ", id)
	id_to_tile[id] = cell

	var world_pos = tilemap.map_to_local(cell)
	astar.add_point(id, world_pos)
	next_id += 1
	return id

func _add_crossroads(tilemap: TileMapLayer, cell: Vector2i):
	crossroads[cell] = Crossroad.new(
		_add_point(tilemap, cell),
		_add_point(tilemap, cell),
	)

func _connect_to_neighbours(neighbours, id):
	for n in neighbours:
		#print("connecting neighbour 1 ", n)
		if not tile_to_id.has(n):
			continue

		#print("connecting 2 ", n)
		var nid = tile_to_id[n]
		if not astar.are_points_connected(id, nid):
			#print("astar connecting... ", id_to_tile[id], " ", id_to_tile[nid])
			astar.connect_points(id, nid)

func _connect_point(tilemap: TileMapLayer, cell: Vector2i):
	var neighbours = [
		cell + Vector2i.DOWN,
		cell + Vector2i.UP,
		cell + Vector2i.LEFT,
		cell + Vector2i.RIGHT,
		cell + Vector2i.UP + Vector2i.LEFT,
		cell + Vector2i.UP + Vector2i.RIGHT,
		cell + Vector2i.DOWN + Vector2i.LEFT,
		cell + Vector2i.DOWN + Vector2i.RIGHT,
	]
	_connect_to_neighbours(neighbours, tile_to_id[cell])

func _connect_crossroads(tilemap: TileMapLayer, cell: Vector2i):
	var crossroad = crossroads[cell]
	_connect_to_neighbours([cell + Vector2i.RIGHT, cell + Vector2i.LEFT], crossroad.horz)
	_connect_to_neighbours([cell + Vector2i.UP, cell + Vector2i.DOWN], crossroad.vert)

func is_rail_tile(tilemap : TileMapLayer, cell: Vector2i) -> bool:
	var data = tilemap.get_cell_tile_data(cell)
	return data != null and not data.get_custom_data("is_station")

# ---------------------------------------------------
# FIND PATH BETWEEN TWO STATIONS
# station tiles are map coordinates
# ---------------------------------------------------
func determine_tile_path(start_tile: Vector2i, end_tile: Vector2i) -> Array[Vector2i]:
	if not tile_to_id.has(start_tile) or not tile_to_id.has(end_tile):
		return []

	var ids = astar.get_id_path(tile_to_id[start_tile], tile_to_id[end_tile])
	var result: Array[Vector2i] = []
	for id in ids:
		result.append(id_to_tile[id])
	return result
