#Autoload
#SpatialUtility
extends Node

func rotate_towards(current_rotation: Quaternion, target_rotation: Quaternion, step: float) -> Quaternion:
	return current_rotation.slerp(target_rotation, step)
