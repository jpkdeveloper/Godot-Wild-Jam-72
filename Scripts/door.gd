class_name Door
extends StaticBody3D

enum DoorAxis {
	x,
	z,
}

var _grid_cell: GridCell = null
var _door_axis: DoorAxis
var _grid_pos: Vector3i

func init(grid_cell: GridCell, door_axis: DoorAxis, grid_pos: Vector3i) -> void:
	_grid_cell = grid_cell
	_door_axis = door_axis
	_grid_pos = grid_pos

func destroy() -> void:
	if(_door_axis == DoorAxis.x):
		_grid_cell.x_door = null
	else:
		_grid_cell.z_door = null
	GameManager.current_level.grid.update_pathing_for_cell(_grid_pos)
	queue_free()
