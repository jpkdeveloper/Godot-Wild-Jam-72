class_name ProjectileAbility
extends Ability

@export var _area: Area3D

var _projectile_data: ProjectileAbilityData:
	get:
		return _ability_data as ProjectileAbilityData

var _has_reoccured: bool  = false
var _duration: float
var _character_body: CharacterBody3D

var _previous_hits: Array[Entity]

func _ready() -> void:
	super()
	_character_body = _body as CharacterBody3D

func init_ability(node: Node3D, ability_data: AbilityData) -> void:

	super(node, ability_data)
	_character_body.collision_mask = LayerUtility.get_bitmask_from_bits(_projectile_data.collider_layers)
	_area.collision_mask = LayerUtility.get_bitmask_from_bits(_projectile_data.hit_layers)

	_duration = _projectile_data._duration + Time.get_unix_time_from_system()

	_character_body.look_at(MapUtility.direction_vectors[_starting_dir])
	_character_body.global_position = MapUtility.cell_to_world_position(_starting_cell)
	_character_body.global_position.y = MapUtility.CELL_CENTER_OFFSET
	_primary_particles.update_position(_character_body.global_position)
	_trail_particles.update_position(_character_body.global_position)
	_enabled = true

func _check_hits() -> void:
	var hits: Array[Node3D] = _area.get_overlapping_bodies()
	if(hits != null && hits.size() > 0):
		for hit: Node3D in hits:
			if(hit is Entity && !_previous_hits.has(hit)):
				hit.reduce_health(_ability_data.damage)
				hit.set_effect(_ability_data.effect_type_set)
				hit.remove_effect(_ability_data.effect_type_unset)

				var entity = hit as Entity
				entity.add_mana(_ability_data.mana_drain)
				_previous_hits.append(hit)

func _check_collisions() -> bool:
	if (_character_body.get_slide_collision_count() > 0):
		return true
	else:
		return false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if(!_enabled):
		return

	_check_hits()
	if(_duration < Time.get_unix_time_from_system() || _check_collisions()):
		_destroy()
		return

	_character_body.velocity = _projectile_data.speed * -_character_body.global_basis.z
	_character_body.move_and_slide()
