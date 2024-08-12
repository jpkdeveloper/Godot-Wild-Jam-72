class_name Door
extends StaticBody3D

enum DoorAxis {
	x,
	z,
}

var _grid_cell: GridCell = null
var _door_axis: DoorAxis

func init(grid_cell: GridCell, door_axis: DoorAxis) -> void:
	_grid_cell = grid_cell
	_door_axis = door_axis

func destroy() -> void:
	if(_door_axis == DoorAxis.x):
		_grid_cell.x_door = null
	else:
		_grid_cell.z_door = null
	queue_free()
