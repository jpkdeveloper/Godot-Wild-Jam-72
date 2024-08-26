class_name Ability
extends Node

enum CastPoint {
	Forward,
	Self,
}

@export var _body: Node3D

var _starting_cell: Vector3i
var _starting_dir: MapUtility.Direction
var _ability_data: AbilityData

var _primary_particles: Particle
var _trail_particles: Particle

var _enabled: bool = false
var _destroyed: bool = false

var _previous_hits: Array[Entity]

func _ready() -> void:
	#_ability_data.primary_particles.update_orientation(_body.global_position, -_body.global_basis.z)
	pass

func init_ability(node: Node3D, ability_data: AbilityData) -> void:
	await get_tree().physics_frame
	call_deferred("_deffered_init_ability", node, ability_data)

func _deffered_init_ability(node: Node3D, ability_data: AbilityData):
	_ability_data = ability_data

	_starting_cell = MapUtility.world_to_cell(node.global_position)
	_starting_dir = MapUtility.get_closest_direction(-node.basis.z)

	if(_ability_data.cast_point == CastPoint.Forward):
		_starting_cell = _starting_cell + Vector3i(MapUtility.direction_vectors[_starting_dir])

	if(_ability_data.primary_particles != null):
		_primary_particles = _ability_data.primary_particles.instantiate() as Particle
		_body.add_child(_primary_particles)

	if(_ability_data.trail_particles != null):
		_trail_particles = _ability_data.trail_particles.instantiate() as Particle
		_body.add_child(_trail_particles)

func _destroy() -> void:
	if(_destroyed):
		return
	_destroyed = true
	_enabled = false

	if(_primary_particles != null):
		_primary_particles.detach()
		_primary_particles.destroy()

	if(_trail_particles != null):
		_trail_particles.detach()
		_trail_particles.destroy()

	_deffered_destroy()

func _init_hit_particles() -> void:
	if(_ability_data.hit_particles != null):
		var _hit_particles: Particle = _ability_data.hit_particles.instantiate() as Particle
		_body.add_child(_hit_particles)
		_hit_particles.detach()
		_hit_particles.destroy()

func _apply_hit_effects(entity: Entity) -> void:
	entity.reduce_health(_ability_data.damage)
	entity.set_effect(_ability_data.effect_type_set, true)
	entity.set_effect(_ability_data.effect_type_unset, false)
	entity.add_mana(_ability_data.mana_drain)
	_previous_hits.append(entity)

func _deffered_destroy() -> void:
	queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(!_enabled):
		return
