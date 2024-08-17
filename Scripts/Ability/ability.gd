class_name Ability
extends CharacterBody3D

enum CastPoint {
	Forward,
	Self,
}

@export var _hitbox: Area3D

@export_group("Variables")
@export var _cast_point: CastPoint = CastPoint.Forward
@export var _mana_cost: int = 1
@export var _damage: int = 1
@export var _mana_drain: int = 1
@export var effect_type_set: EffectUtility.EffectType
@export var effect_type_unset: EffectUtility.EffectType

@export_group("Particles")
@export var _primary_particles: Particle
@export var _trail_particles: Particle
@export var _hit_particles_prefab: String
@export var _primary_linger_duration: float = 2
@export var _trail_linger_duration: float = 2
@export var _hit_linger_duration: float = 2

var _entity: Entity

var _starting_cell: Vector3i
var _starting_dir: MapUtility.Direction

var _enabled: bool = false
var _destroyed: bool = false
var _is_primary_cast: = false

func _ready() -> void:
	pass

func init_ability(
	entity: Entity,
	facing_dir: MapUtility.Direction,
	cell: Vector3i,
	primary_cast: bool) -> void:

	_entity = entity

	if(_cast_point == CastPoint.Forward):
		_starting_cell = cell + Vector3i(MapUtility.direction_vectors[facing_dir])
	else:
		_starting_cell = cell

	_starting_dir = facing_dir
	_is_primary_cast = primary_cast

	if(_primary_particles != null):
		_primary_particles.init_particle()

	if(_trail_particles != null):
		_trail_particles.init_particle()

func _destroy() -> void:
	if(_destroyed):
		return
	_destroyed = true
	_enabled = false

	if(_primary_particles != null):
		_primary_particles.destroy(_primary_linger_duration, global_position)

	if(_trail_particles != null):
		_trail_particles.destroy(_trail_linger_duration, global_position)

	_deffered_destroy()

func _deffered_destroy() -> void:
	queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(!_enabled):
		return
	_primary_particles.update_orientation(self.global_position, -self.global_basis.z)
