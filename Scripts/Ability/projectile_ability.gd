class_name ProjectileAbility
extends Ability

@export var _speed: float = 5
@export var _duration: float = 10
@export var _pierces: bool = false

var _has_reoccured:  = false

var _previous_hits: Array[Entity]

func _ready() -> void:
	super()

func init_ability(
	node: Node3D,
	facing_dir: MapUtility.Direction,
	cell: Vector3i,
	primary_cast: bool) -> void:
	super(node, facing_dir, cell, primary_cast)
	_duration = _duration + Time.get_unix_time_from_system()

	look_at(MapUtility.direction_vectors[_starting_dir])
	global_position = GameManager.current_level.grid.grid_index_to_world_position(_starting_cell)
	global_position.y = MapUtility.CELL_CENTER_OFFSET
	_enabled = true

func _check_hits():
	var hits: Array[Node3D] = _hitbox.get_overlapping_bodies()
	if(hits != null && hits.size() > 0):
		for hit in hits:
			if(hit is Entity && !_previous_hits.has(hit)):
				hit.reduce_health(_damage)
				hit.set_effect(effect_type_set)
				hit.remove_effect(effect_type_unset)

				if(_node is Entity):
					var entity = _node as Entity
					entity.add_mana(_mana_drain)
				_previous_hits.append(hit)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if(!_enabled):
		return

	if(_duration < Time.get_unix_time_from_system()):
		_destroy()
		return

	velocity = _speed * -global_basis.z
	move_and_slide()
	_primary_particles.update_orientation(global_position, -global_basis.z)

	_check_hits()
