class_name AbilityData
extends Resource

enum CastPoint {
	Forward,
	Self,
}

@export_group("Variables")
@export var _hit_layers: Array[LayerUtility.Layer]
@export var _cast_point: CastPoint = CastPoint.Forward
@export var _mana_cost: int = 1
@export var _damage: int = 1
@export var _mana_drain: int = 1
@export var effect_type_set: EffectUtility.EffectType
@export var effect_type_unset: EffectUtility.EffectType

@export_group("Particles")
@export var _primary_particles: PackedScene
@export var _trail_particles: PackedScene
@export var _hit_particles_scene: PackedScene

@export var _primary_particles_offset: Vector3
@export var _trail_particles_offset: Vector3
@export var _hit_particles_scene_offset: Vector3

@export var _primary_linger_duration: float = 2
@export var _trail_linger_duration: float = 2
@export var _hit_linger_duration: float = 2

# Public read-only properties
var hit_layers: Array[LayerUtility.Layer]:
	get:
		return _hit_layers

var cast_point: CastPoint:
	get:
		return _cast_point

var mana_cost: int:
	get:
		return _mana_cost

var damage: int:
	get:
		return _damage

var mana_drain: int:
	get:
		return _mana_drain

var primary_particles: PackedScene:
	get:
		return _primary_particles

var trail_particles: PackedScene:
	get:
		return _trail_particles

var hit_particles_scene: PackedScene:
	get:
		return _hit_particles_scene

var primary_particles_offset: Vector3:
	get:
		return _primary_particles_offset

var trail_particles_offset: Vector3:
	get:
		return _trail_particles_offset

var hit_particles_scene_offset: Vector3:
	get:
		return _hit_particles_scene_offset

var primary_linger_duration: float:
	get:
		return _primary_linger_duration

var trail_linger_duration: float:
	get:
		return _trail_linger_duration

var hit_linger_duration: float:
	get:
		return _hit_linger_duration
