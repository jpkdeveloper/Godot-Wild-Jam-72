class_name ProjectileAbility
extends Ability

@export var _area: Area3D

var _projectile_data: ProjectileAbilityData:
	get:
		return _ability_data as ProjectileAbilityData
var _has_reoccured:  = false
var _duration: float
var _character_body: CharacterBody3D

var _previous_hits: Array[Entity]

func _ready() -> void:
	super()
	_character_body = _body as CharacterBody3D

func init_ability(node: Node3D, ability_data: AbilityData) -> void:

	super(node, ability_data)
	_duration = _projectile_data._duration + Time.get_unix_time_from_system()

	_character_body.look_at(MapUtility.direction_vectors[_starting_dir])
	_character_body.global_position = MapUtility.cell_to_world_position(_starting_cell)
	_character_body.global_position.y = MapUtility.CELL_CENTER_OFFSET
	_primary_particles.update_orientation(_character_body.global_position, -_character_body.global_basis.z)
	_trail_particles.update_orientation(_character_body.global_position, -_character_body.global_basis.z)
	_enabled = true

func _check_hits():
	var hits: Array[Node3D] = _area.get_overlapping_bodies()
	if(hits != null && hits.size() > 0):
		for hit in hits:
			if(hit is Entity && !_previous_hits.has(hit)):
				hit.reduce_health(_ability_data.damage)
				hit.set_effect(_ability_data.effect_type_set)
				hit.remove_effect(_ability_data.effect_type_unset)

				if(hit is Entity):
					var entity = hit as Entity
					entity.add_mana(_ability_data.mana_drain)
				_previous_hits.append(hit)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if(!_enabled):
		return

	if(_duration < Time.get_unix_time_from_system()):
		_destroy()
		return

	_character_body.velocity = _projectile_data.speed * -_character_body.global_basis.z
	_character_body.move_and_slide()
	#_primary_particles.update_orientation(_character_body.global_position, -_character_body.global_basis.z)

	_check_hits()
