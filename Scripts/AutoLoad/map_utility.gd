#AutoLoad
#MapUtility
extends Node

const CELL_SIZE: float = 5.0
const CELL_CENTER_OFFSET: float = CELL_SIZE / 2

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

func get_closest_direction(direction: Vector3) -> Direction:
	direction = direction.normalized()
	var closest_direction: Direction
	var max_dot: float = -INF

	for key: Direction in direction_vectors.keys():
		var direction_vector: Vector3 = direction_vectors[key]
		var dot: float = direction.dot(direction_vector)
		if dot > max_dot:
			max_dot = dot
			closest_direction = key

	return closest_direction

func world_to_cell(world_position: Vector3) -> Vector3i:
	var vector: Vector3 = Vector3(
		(world_position.x) / CELL_SIZE,
		0,
		(world_position.z) /CELL_SIZE)

	return Vector3i(floor(vector.x), 0, floor(vector.z))

func cell_to_world_position(cell_position: Vector3i) -> Vector3:
	return Vector3(
		(cell_position.x * CELL_SIZE) + CELL_CENTER_OFFSET,
		0,
		(cell_position.z * CELL_SIZE) + CELL_CENTER_OFFSET
	)

# Function to get new direction when rotating left
func left_direction(current_direction: Direction) -> Direction:
	var new_index: int = (current_direction - 1 + 4) % 4
	return Direction.values()[new_index]

# Function to get new direction when rotating right
func right_direction(current_direction: Direction) -> Direction:
	var new_index: int = (current_direction + 1) % 4
	return Direction.values()[new_index]

func opposite_direction(current_direction: Direction) -> Direction:
	var new_index: int = (current_direction + 2) % 4
	return Direction.values()[new_index]
