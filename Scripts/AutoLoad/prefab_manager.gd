#AutoLoad
#PrefabManager
extends Node

var _door_dict: Dictionary = {}
var _particle_dict: Dictionary = {}
var _ability_dict: Dictionary = {}

@export var _jail_door_locked: PackedScene
@export var _jail_door_unlocked: PackedScene
@export var _wooden_door_locked: PackedScene
@export var _wooden_door_unlocked: PackedScene

@export var _spark_ability: PackedScene
@export var _sap_ability: PackedScene
@export var _chilling_touch_ability: PackedScene
@export var _cast_light_ability: PackedScene
@export var _conjure_water_ability: PackedScene
@export var _fireball_ability: PackedScene

func _ready():
	_door_dict = {
		"Jail_Door_Locked": _jail_door_locked,
		"Jail_Door_Unlocked": _jail_door_unlocked,
		"Wooden_Door_Locked": _wooden_door_locked,
		"Wooden_Door_Unlocked": _wooden_door_unlocked
	}

func try_get_door_prefab(prefab_string: String) -> Door:
	if(_door_dict.has(prefab_string)):
		var door_scene: PackedScene = _door_dict[prefab_string]
		var door_obj: Door
		door_obj = door_scene.instantiate() as Door
		return door_obj
	else:
		#push_error(prefab_string, " is not a valid door prefab")
		return null
