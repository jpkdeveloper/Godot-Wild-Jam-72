class_name Map
extends Node

@export var _grid_map_floor: GridMap
@export var _grid_map_wall_x: GridMap
@export var _grid_map_wall_z: GridMap

func get_floor_index_from_world_pos(world_pos: Vector3) -> Vector3i:
	world_pos = Vector3(world_pos.x, 0, world_pos.z)
	return _grid_map_floor.local_to_map(world_pos);

func get_wall_index_from_world_pos_and_dir(world_pos: Vector3, dir: MapUtility.Direction) -> Vector3i:
	world_pos = Vector3(world_pos.x, 0, world_pos.z)
	if(dir == MapUtility.Direction.North || dir == MapUtility.Direction.South):
		return _grid_map_wall_z.local_to_map(world_pos);
	else:
		return _grid_map_wall_x.local_to_map(world_pos);

func is_floor_cell_occupied_at_index(index: Vector3i) -> bool:
	var cell_item: int = _grid_map_floor.get_cell_item_orientation(index)
	if(cell_item != -1):
		return true
	else:
		return false

func is_wall_cell_occupied_at_index_and_dir(index: Vector3i, dir: MapUtility.Direction) -> bool:
	var cell_item: int
	if(dir == MapUtility.Direction.North || dir == MapUtility.Direction.South):
		cell_item = _grid_map_wall_z.get_cell_item_orientation(index)
	else:
		cell_item = _grid_map_wall_x.get_cell_item_orientation(index)

	if(cell_item != -1):
		return true
	else:
		return false
