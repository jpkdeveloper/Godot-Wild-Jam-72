extends Node3D
class_name Map

enum Direction {
	North,
	East,
	South,
	West
}

func can_path_in_dir(from : Vector3i, dir : Direction):
	return false

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
