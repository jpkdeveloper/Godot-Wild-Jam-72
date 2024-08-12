#AutoLoad
#MapUtility
extends Node

const CELL_SIZE = 5.0

enum Direction {
	North = 0, # -Z
	East  = 1, # +X
	South = 2, # +Z
	West  = 3  # -X
}

var direction_vectors: Dictionary = {
	Direction.North: Vector3.FORWARD,
	Direction.East: Vector3.RIGHT,
	Direction.South: Vector3.BACK,
	Direction.West: Vector3.LEFT
}

# Function to get new direction when rotating left
func left_direction(current_direction: Direction) -> Direction:
	var new_index = (current_direction - 1 + 4) % 4
	return Direction.values()[new_index]

# Function to get new direction when rotating right
func right_direction(current_direction: Direction) -> Direction:
	var new_index = (current_direction + 1) % 4
	return Direction.values()[new_index]

func opposite_direction(current_direction: Direction):
	var new_index = (current_direction + 2) % 4
	return Direction.values()[new_index]

func get_wall_world_offset_from_dir(dir: MapUtility.Direction) -> Vector3:
	if(dir == MapUtility.Direction.North || dir == MapUtility.Direction.West):
		return Vector3.ZERO
	else:
		return MapUtility.direction_vectors[dir] * MapUtility.CELL_SIZE

func get_door_world_offset_from_dir(dir: MapUtility.Direction) -> Vector3:
	return get_wall_world_offset_from_dir(dir)

func get_floor_world_offset_from_dir(dir: MapUtility.Direction) -> Vector3:
	return MapUtility.direction_vectors[dir] * MapUtility.CELL_SIZE
