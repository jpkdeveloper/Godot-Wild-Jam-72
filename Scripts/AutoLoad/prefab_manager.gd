#AutoLoad
#PrefabManager
extends Node

var _door_dict: Dictionary = {}
var _particle_dict: Dictionary = {}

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
		return door_obj
	else:
		return null

func try_get_particle_prefab(prefab_string: String) -> Particle:
		if(_particle_dict.has(prefab_string)):
			var particle_scene: PackedScene = _particle_dict[prefab_string]
			var particle_obj: Particle
			particle_obj = particle_scene.instantiate() as Particle
			return particle_obj
		else:
			return null
