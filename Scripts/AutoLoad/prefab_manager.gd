#AutoLoad
#PrefabManager
extends Node

var _door_dict: Dictionary = {}

@export var _jail_door_locked: PackedScene
@export var _jail_door_unlocked: PackedScene
@export var _wooden_door_locked: PackedScene
@export var _wooden_door_unlocked: PackedScene

@export var _area_ability_scene: PackedScene
@export var _projectile_ability_scene: PackedScene

@export_group("Particles")
@export var _burning_particles: PackedScene

func _ready() -> void:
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

func get_burning_particles_prefab() -> Particle:
	return _burning_particles.instantiate()

func get_area_ability_prefab() -> AreaAbility:
	return _area_ability_scene.instantiate()

func get_projectile_ability_prefab() -> ProjectileAbility:
	return _projectile_ability_scene.instantiate()
