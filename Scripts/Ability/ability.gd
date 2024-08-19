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

func _ready() -> void:
	#_ability_data.primary_particles.update_orientation(_body.global_position, -_body.global_basis.z)
	pass

func init_ability(node: Node3D, ability_data: AbilityData) -> void:

	_ability_data = ability_data

	_starting_cell = MapUtility.world_to_cell(node.global_position)
	_starting_dir = MapUtility.get_closest_direction(-node.basis.z)

	if(_ability_data.cast_point == CastPoint.Forward):
		_starting_cell = _starting_cell + Vector3i(MapUtility.direction_vectors[_starting_dir])

	if(_ability_data.primary_particles != null):
		_primary_particles = _ability_data.primary_particles.instantiate() as Particle
		_body.add_child(_primary_particles)
		_primary_particles.position += _ability_data.primary_particles_offset

	if(_ability_data.trail_particles != null):
		_trail_particles = _ability_data.trail_particles.instantiate() as Particle
		_body.add_child(_trail_particles)
		_trail_particles.position += _ability_data.trail_particles_offset

func _destroy() -> void:
	if(_destroyed):
		return
	_destroyed = true
	_enabled = false

	if(_primary_particles != null):
		_primary_particles.destroy(_ability_data.primary_linger_duration)

	if(_trail_particles != null):
		_trail_particles.destroy(_ability_data.trail_linger_duration)

	_deffered_destroy()

func _deffered_destroy() -> void:
	queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if(!_enabled):
		return
