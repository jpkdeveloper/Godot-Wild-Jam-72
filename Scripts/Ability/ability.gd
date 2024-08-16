class_name Ability
extends CharacterBody3D

enum CastPoint {
	Forward,
	Self,
}

@export var hitbox: Area3D

@export_group("Particles")
@export var primary_particles: Particle
@export var trail_particles: Particle
@export var hit_particles_prefab: String
@export var primary_linger_duration: float = 2
@export var trail_linger_duration: float = 2
@export var hit_linger_duration: float = 2

@export_group("Variables")
@export var cast_point: CastPoint = CastPoint.Forward
@export var damage: int = 1

var starting_cell: Vector3i
var starting_dir: MapUtility.Direction

var enabled: bool = false
var destroyed: bool = false
var is_primary_cast: = false

func _ready() -> void:
	pass

func init_ability(facing_dir: MapUtility.Direction, cell: Vector3i, primary_cast: bool) -> void:
	if(cast_point == CastPoint.Forward):
		starting_cell = cell + Vector3i(MapUtility.direction_vectors[facing_dir])
	else:
		starting_cell = cell

	starting_dir = facing_dir
	is_primary_cast = primary_cast
	primary_particles.init_particle()

func _destroy() -> void:
	if(destroyed):
		return
	destroyed = true
	enabled = false

	if(primary_particles != null):
		primary_particles.destroy(primary_linger_duration, global_position)

	if(trail_particles != null):
		trail_particles.destroy(trail_linger_duration, global_position)

	_deffered_destroy()

func _deffered_destroy() -> void:
	queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(!enabled):
		return
	primary_particles.update_orientation(self.global_position, -self.global_basis.z)
