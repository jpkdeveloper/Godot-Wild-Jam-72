class_name Ability
extends CharacterBody3D

@export_group("Particles")
@export var primary_particles_prefab: String
@export var hit_particles_prefab: String
@export var primary_linger_duration: float = 2
@export var hit_linger_duration: float = 2

@export var damage: int = 1

var starting_cell: Vector3i
var starting_dir: MapUtility.Direction

var primary_particles: Particle
var enabled: bool = false

func _ready() -> void:
	pass

func init_ability(facing_dir: MapUtility.Direction, cell: Vector3i) -> void:
	starting_dir = facing_dir
	starting_cell = cell

func _destroy() -> void:
	primary_particles.destroy(primary_linger_duration)
	queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(!enabled):
		return
	primary_particles.update_orientation(self.global_position, -self.global_basis.z)
