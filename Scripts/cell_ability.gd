class_name CellAbility
extends Ability

enum Area {
	Single = 0,
	Cross  = 1,
}

@export var area_type: Area

@export_group("Cell Persistence")
@export var persists: bool = false
@export var duration: float = 0
@export var tick_interval: float = 0

func _ready() -> void:
	super()

func init_ability(facing_dir: MapUtility.Direction, cell: Vector3i) -> void:
	super(facing_dir, cell)


	look_at(MapUtility.direction_vectors[starting_dir])
	global_position = GameManager.current_level.grid.grid_index_to_world_position(starting_cell)
	primary_particles = PrefabManager.try_get_particle_prefab(primary_particles_prefab)
	get_tree().get_root().add_child(primary_particles)
	enabled = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
