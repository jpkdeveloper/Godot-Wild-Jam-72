class_name Grid
extends Node

@export var cell_size: int = 5

var grid: Dictionary = {}

func _ready() -> void:
	pass

func set_grid_cell(x: int, z: int, grid_index: GridIndex) -> void:
	var key = Vector2i(x, z)
	grid[key] = grid_index

func get_grid_cell(x: int, z: int) -> GridIndex:
	var key = Vector2i(x, z)
	return grid.get(key, null)

func is_grid_cell_set(x: int, z: int) -> bool:
	var key = Vector2i(x, z)
	return grid.has(key)

func world_to_grid_position(world_position: Vector2) -> Vector2i:
	return Vector2i(world_position.x / cell_size, world_position.y / cell_size)

func grid_to_world_position(grid_position: Vector2i) -> Vector2:
	return Vector2(grid_position.x * cell_size, grid_position.y * cell_size)
