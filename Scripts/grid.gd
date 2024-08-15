class_name Grid
extends Node

@export var _grid_map_floor: GridMap
@export var _grid_map_boundary_x: GridMap
@export var _grid_map_boundary_z: GridMap

var grid_dict: Dictionary = {}
var astar: AStar3D
var astar_idx_to_id: Dictionary = {}

func init_grid() -> void:
	var floor_indicies: Array[Vector3i] = _grid_map_floor.get_used_cells()
	var boundary_x_indicies: Array[Vector3i] = _grid_map_boundary_x.get_used_cells()
	var boundary_z_indicies: Array[Vector3i] = _grid_map_boundary_z.get_used_cells()

	for index in floor_indicies:
		if(!is_grid_cell_set(index.x, index.z)):
			set_grid_cell(index.x, index.z)
		grid_dict[index].ground = true

	var boundary_x_mesh_library: MeshLibrary = _grid_map_boundary_x.mesh_library
	var item_list: PackedInt32Array = boundary_x_mesh_library.get_item_list()

	for item in item_list:
		pass
		#print(item)

	for index in boundary_x_indicies:
		if(!is_grid_cell_set(index.x, index.z)):
			set_grid_cell(index.x, index.z)
		var cell_mesh_index: int = _grid_map_boundary_x.get_cell_item(index)
		var cell_mesh_name: String = boundary_x_mesh_library.get_item_name(cell_mesh_index)
		var cell_mesh_transform: Transform3D = boundary_x_mesh_library.get_item_mesh_transform(cell_mesh_index)
		var door_prefab: Door = PrefabManager.try_get_door_prefab(cell_mesh_name)
		if(door_prefab != null):
			door_prefab.init(grid_dict[index], Door.DoorAxis.x)
			grid_dict[index].x_door = door_prefab
			door_prefab.transform = cell_mesh_transform
			door_prefab.basis = _grid_map_boundary_x.get_cell_item_basis(index)
			var pos: Vector3 = _grid_map_boundary_x.map_to_local(index)
			door_prefab.position.z = pos.z + door_prefab.position.x
			door_prefab.position.x = pos.x
		else:
			grid_dict[index].x_wall = true

	var boundary_z_mesh_library: MeshLibrary = _grid_map_boundary_z.mesh_library
	for index in boundary_z_indicies:
		if(!is_grid_cell_set(index.x, index.z)):
			set_grid_cell(index.x, index.z)
		var cell_mesh_index: int = _grid_map_boundary_z.get_cell_item(index)
		var cell_mesh_name: String = boundary_z_mesh_library.get_item_name(cell_mesh_index)
		var cell_mesh_transform: Transform3D = boundary_z_mesh_library.get_item_mesh_transform(cell_mesh_index)
		var door_prefab: Door = PrefabManager.try_get_door_prefab(cell_mesh_name)
		if(door_prefab != null):
			door_prefab.init(grid_dict[index], Door.DoorAxis.z)
			grid_dict[index].z_door = door_prefab
			door_prefab.transform = cell_mesh_transform
			door_prefab.basis = _grid_map_boundary_z.get_cell_item_basis(index)
			var pos: Vector3 = _grid_map_boundary_z.map_to_local(index)
			door_prefab.position.z = pos.z
			door_prefab.position.x = pos.x + door_prefab.position.x
		else:
			grid_dict[index].z_wall = true

	_build_pathfinding_map()

func set_grid_cell(x: int, z: int) -> void:
	var key: Vector3i = Vector3i(x, 0, z)
	grid_dict[key] = GridCell.new()

func get_grid_cell(x: int, z: int) -> GridCell:
	var key: Vector3i = Vector3i(x, 0, z)
	return grid_dict.get(key, null)

func is_grid_cell_set(x: int, z: int) -> bool:
	var key: Vector3i = Vector3i(x, 0, z)
	return grid_dict.has(key)

func world_to_grid_index(world_position: Vector3) -> Vector3i:
	return Vector3i(
		(world_position.x - MapUtility.CELL_CENTER_OFFSET) / MapUtility.CELL_SIZE,
		0,
		(world_position.z - MapUtility.CELL_CENTER_OFFSET) / MapUtility.CELL_SIZE
	)

func grid_index_to_world_position(grid_position: Vector3i) -> Vector3:
	return Vector3(
		(grid_position.x * MapUtility.CELL_SIZE) + MapUtility.CELL_CENTER_OFFSET,
		0,
		(grid_position.z * MapUtility.CELL_SIZE) + MapUtility.CELL_CENTER_OFFSET
	)

func get_floor_index_from_world_pos(world_pos: Vector3) -> Vector3i:
	world_pos = Vector3(world_pos.x, 0, world_pos.z)
	return _grid_map_floor.local_to_map(world_pos);

func get_next_index_from_dir(current_index: Vector3i, dir: MapUtility.Direction) -> Vector3i:
	var index_offset: Vector3i = _get_index_offset_from_dir(dir)
	return current_index + index_offset

func check_boundary_from_dir(current_index: Vector3i, dir: MapUtility.Direction) -> bool:
	var index_offset: Vector3i = _get_boundary_index_offset_from_dir(dir)
	var grid_cell: GridCell = grid_dict.get(current_index + index_offset, null)

	if(grid_cell == null):
		return false

	if(dir == MapUtility.Direction.North || dir == MapUtility.Direction.South):
		if(grid_cell.z_door != null || grid_cell.z_wall == true):
			return true
	else:
		if(grid_cell.x_door != null || grid_cell.x_wall == true):
			return true
	return false

func _get_boundary_index_offset_from_dir(dir: MapUtility.Direction) -> Vector3i:
	if(dir == MapUtility.Direction.North || dir == MapUtility.Direction.West):
		return Vector3.ZERO
	else:
		return MapUtility.direction_vectors[dir]

func _get_index_offset_from_dir(dir: MapUtility.Direction) -> Vector3:
	return MapUtility.direction_vectors[dir]

func get_pathfinding_point_id(cell_idx: Vector3i):
	return astar_idx_to_id[cell_idx]

func get_grid_path(from_idx: Vector3i, to_idx: Vector3i) -> PackedVector3Array:
	var from_id = get_pathfinding_point_id(from_idx)
	var to_id = get_pathfinding_point_id(to_idx)
	return astar.get_point_path(from_id, to_id)

func _build_pathfinding_map():
	astar = AStar3D.new()

	for idx in grid_dict:
		var point_id = astar.get_available_point_id()
		astar_idx_to_id[idx] = point_id
		astar.add_point(point_id, idx)

	for current_idx in grid_dict:
		for dir in MapUtility.Direction.values():
			var adjacent_idx: Vector3i = GameManager.current_level.grid.get_next_index_from_dir(current_idx, dir)
			var adjacent_cell: GridCell = GameManager.current_level.grid.grid_dict.get(adjacent_idx, null)

			if adjacent_cell == null or not adjacent_cell.ground:
				continue

			var has_boundary: bool = GameManager.current_level.grid.check_boundary_from_dir(current_idx, dir)
			if has_boundary:
				continue

			var current_id = astar_idx_to_id[current_idx]
			var adjacent_id = astar_idx_to_id[adjacent_idx]
			if not astar.are_points_connected(current_id, adjacent_id):
				astar.connect_points(current_id, adjacent_id)
