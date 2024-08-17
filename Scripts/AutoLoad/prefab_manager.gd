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

	_particle_dict = {
		"Torch_Light_Particle": _jail_door_locked,
		"Cast_Light_Particle": _jail_door_locked,
		"Chilling_Touch_Particle": _jail_door_locked,
		"Minor_Heal_Particle": _jail_door_locked,
		"Conjure_Water_Particle": _jail_door_locked,
		"Gust_Particle": _jail_door_locked,
		"Shocking_Touch_Particle": _jail_door_locked
	}

	_ability_dict = {
		"Spark_Ability": _spark_ability,
		"Sap_Ability": _sap_ability,
		"Chilling_Touch_Ability": _chilling_touch_ability,
		"Cast_Light_Ability": _cast_light_ability,
		"Conjure_Water_Ability": _conjure_water_ability,
		"Fireball_Ability": _fireball_ability,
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

func try_get_particle_prefab(prefab_string: String) -> Particle:
	if(_particle_dict.has(prefab_string)):
		var particle_scene: PackedScene = _particle_dict[prefab_string]
		var particle_obj: Particle
		particle_obj = particle_scene.instantiate() as Particle
		return particle_obj
	else:
		#push_error(prefab_string, " is not a valid particle prefab")
		return null

func try_get_ability_prefab(prefab_string: String) -> Ability:
	if(_ability_dict.has(prefab_string)):
		var ability_scene: PackedScene = _ability_dict[prefab_string]
		var ability_obj: Ability
		ability_obj = ability_scene.instantiate() as Ability
		return ability_obj
	else:
		push_error(prefab_string, " is not a valid ability prefab")
		return null
