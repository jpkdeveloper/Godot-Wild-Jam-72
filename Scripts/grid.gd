class_name Grid
extends Node

@export var _grid_map_floor: GridMap
@export var _grid_map_boundary_x: GridMap
@export var _grid_map_boundary_z: GridMap

var grid: Dictionary = {}

func init_grid() -> void:
	var floor_indicies: Array[Vector3i] = _grid_map_floor.get_used_cells()
	var boundary_x_indicies: Array[Vector3i] = _grid_map_boundary_x.get_used_cells()
	var boundary_z_indicies: Array[Vector3i] = _grid_map_boundary_z.get_used_cells()

	for index in floor_indicies:
		if(!is_grid_index_set(index.x, index.z)):
			set_grid_index(index.x, index.z)
		grid[index].ground = true

	var boundary_x_mesh_library: MeshLibrary = _grid_map_boundary_x.mesh_library
	for index in boundary_x_indicies:
		if(!is_grid_index_set(index.x, index.z)):
			set_grid_index(index.x, index.z)
		var cell_mesh_index: int = _grid_map_boundary_x.get_cell_item(index)
		var cell_mesh_name: String = boundary_x_mesh_library.get_item_name(cell_mesh_index)
		var door_prefab: Door = PrefabManager.try_get_door_prefab(cell_mesh_name)
		if(door_prefab != null):
			grid[index].x_door = true
			door_prefab.basis = _grid_map_boundary_x.get_cell_item_basis(index)
		else:
			grid[index].x_wall = true

	var boundary_z_mesh_library: MeshLibrary = _grid_map_boundary_z.mesh_library
	for index in boundary_z_indicies:
		if(!is_grid_index_set(index.x, index.z)):
			set_grid_index(index.x, index.z)
		var cell_mesh_index: int = _grid_map_boundary_z.get_cell_item(index)
		var cell_mesh_name: String = boundary_z_mesh_library.get_item_name(cell_mesh_index)
		var door_prefab: Door = PrefabManager.try_get_door_prefab(cell_mesh_name)
		if(door_prefab != null):
			grid[index].z_door = true
			door_prefab.basis = _grid_map_boundary_z.get_cell_item_basis(index)
		else:
			grid[index].z_wall = true


func set_grid_index(x: int, z: int) -> void:
	var key: Vector3i = Vector3i(x, 0, z)
	grid[key] = GridIndex.new()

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

func get_floor_index_from_world_pos(world_pos: Vector3) -> Vector3i:
	world_pos = Vector3(world_pos.x, 0, world_pos.z)
	return _grid_map_floor.local_to_map(world_pos);

func get_boundary_index_from_world_pos_and_dir(world_pos: Vector3, dir: MapUtility.Direction) -> Vector3i:
	world_pos = Vector3(world_pos.x, 0, world_pos.z)
	if(dir == MapUtility.Direction.North || dir == MapUtility.Direction.South):
		return _grid_map_boundary_z.local_to_map(world_pos);
	else:
		return _grid_map_boundary_x.local_to_map(world_pos);

func is_floor_cell_occupied_at_index(index: Vector3i) -> bool:
	var cell_item: int = _grid_map_floor.get_cell_item_orientation(index)
	if(cell_item != -1):
		return true
	else:
		return false

func is_boundary_cell_occupied_at_index_and_dir(index: Vector3i, dir: MapUtility.Direction) -> bool:
	var cell_item: int
	if(dir == MapUtility.Direction.North || dir == MapUtility.Direction.South):
		cell_item = _grid_map_boundary_z.get_cell_item_orientation(index)
	else:
		cell_item = _grid_map_boundary_x.get_cell_item_orientation(index)

	if(cell_item != -1):
		return true
	else:
		return false
