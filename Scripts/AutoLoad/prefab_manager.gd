#AutoLoad
#PrefabManager
extends Node

var _door_dict: Dictionary = {}

@export var jail_door_locked: PackedScene
@export var jail_door_unlocked: PackedScene
@export var wooden_door_locked: PackedScene
@export var wooden_door_unlocked: PackedScene

func _ready():
	_door_dict = {
		"Jail_Door_Locked": jail_door_locked,
		"Jail_Door_Unlocked": jail_door_unlocked,
		"Wooden_Door_Locked": wooden_door_locked,
		"Wooden_Door_Unlocked": wooden_door_unlocked
	}

func try_get_door_prefab(prefab_string: String) -> Door:
	if(_door_dict.has(prefab_string)):
		var door_scene: PackedScene = _door_dict[prefab_string]
		var door_obj: Door
		door_obj = door_scene.instantiate() as Door
		get_tree().root.add_child(door_obj)
		return door_obj
	else:
		return null
