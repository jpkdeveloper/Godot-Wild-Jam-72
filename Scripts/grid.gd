class_name Grid
extends Node

var grid: Dictionary = {}

func _ready() -> void:
	pass

func set_grid_index(x: int, z: int, grid_index: GridIndex) -> void:
	var key: Vector3i = Vector3i(x, 0, z)
	grid[key] = grid_index

func get_grid_index(x: int, z: int) -> GridIndex:
	var key: Vector3i = Vector3i(x, 0, z)
	return grid.get(key, null)

func is_grid_index_set(x: int, z: int) -> bool:
	var key: Vector3i = Vector3i(x, 0, z)
	return grid.has(key)

func world_to_grid_index(world_position: Vector3) -> Vector3i:
	return Vector3i(world_position.x / MapUtility.CELL_SIZE, 0, world_position.y / MapUtility.CELL_SIZE)

func grid_index_to_world_position(grid_position: Vector3i) -> Vector3:
	return Vector3(grid_position.x * MapUtility.CELL_SIZE, 0, grid_position.y * MapUtility.CELL_SIZE)
