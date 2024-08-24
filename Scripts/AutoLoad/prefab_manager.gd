#AutoLoad
#PrefabManager
extends Node

var _door_dict: Dictionary = {}
var _trap_dict: Dictionary = {}

@export_group("Door Prefabs")
@export var _jail_door_locked: PackedScene
@export var _jail_door_unlocked: PackedScene
@export var _wooden_door_locked: PackedScene
@export var _wooden_door_unlocked: PackedScene

@export_group("Trap Prefabs")
@export var _firewall_trap: PackedScene
@export var _fireball_trap: PackedScene

@export_group("Base Ability Prefabs")
@export var _area_ability_scene: PackedScene
@export var _projectile_ability_scene: PackedScene

@export_group("Particle Prefabs")
@export var _burning_particles: PackedScene
@export var _drenched_particles: PackedScene

func _ready() -> void:
	_door_dict = {
		"Jail_Door_Locked": _jail_door_locked,
		"Jail_Door_Unlocked": _jail_door_unlocked,
		"Wooden_Door_Locked": _wooden_door_locked,
		"Wooden_Door_Unlocked": _wooden_door_unlocked
	}

	_trap_dict = {
		"Fireball_Trap": _fireball_trap,
		"Firewall_Trap": _firewall_trap,
	}

func try_get_door_prefab(prefab_string: String) -> Door:
	if(_door_dict.has(prefab_string)):
		var door_scene: PackedScene = _door_dict[prefab_string]
		var door_obj: Door = door_scene.instantiate() as Door
		return door_obj
	else:
		#push_error(prefab_string, " is not a valid door prefab")
		return null

func try_get_trap_prefab(prefab_string: String) -> Trap:
	if(_trap_dict.has(prefab_string)):
		var trap_scene: PackedScene = _trap_dict[prefab_string]
		var trap_obj: Trap
		trap_obj = trap_scene.instantiate() as Trap
		return trap_obj
	else:
		#push_error(prefab_string, " is not a valid door prefab")
		return null

func get_burning_particles_prefab() -> Particle:
	return _burning_particles.instantiate()

func get_drenched_particles_prefab() -> Particle:
	return _drenched_particles.instantiate()

func get_area_ability_prefab() -> AreaAbility:
	return _area_ability_scene.instantiate()

func get_projectile_ability_prefab() -> ProjectileAbility:
	return _projectile_ability_scene.instantiate()
