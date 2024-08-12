#AutoLoad
#MapUtility
extends Node

const CELL_SIZE = 5.0
const CELL_CENTER_OFFSET = CELL_SIZE / 2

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
