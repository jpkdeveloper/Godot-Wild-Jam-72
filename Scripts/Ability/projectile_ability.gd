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

var _collision_mask: int
var _hit_mask: int

func _ready() -> void:
	super()
	_character_body = _body as CharacterBody3D

func init_ability(node: Node3D, ability_data: AbilityData) -> void:

	super(node, ability_data)
	_collision_mask = LayerUtility.get_bitmask_from_bits(_projectile_data.collider_layers)
	_hit_mask = LayerUtility.get_bitmask_from_bits(_projectile_data.hit_layers)
	var mask_array: Array[int]
	mask_array.append(_collision_mask)
	mask_array.append(_hit_mask)
	_area.collision_mask = LayerUtility.get_bitmask_from_bits(mask_array)

	_duration = _projectile_data._duration + Time.get_unix_time_from_system()

	_character_body.look_at(MapUtility.direction_vectors[_starting_dir])
	_character_body.global_position = MapUtility.cell_to_world_position(_starting_cell)
	_character_body.global_position.y = MapUtility.CELL_CENTER_OFFSET
	_primary_particles.update_position(_character_body.global_position)
	_trail_particles.update_position(_character_body.global_position)
	_enabled = true

func _resolve_overlapping_bodies() -> bool:
	var has_collided: bool = false
	var bodies: Array[Node3D] = _area.get_overlapping_bodies()
	if(bodies != null && bodies.size() > 0):
		for body: Node3D in bodies:
			if(body is GridMap):
				var gridMap: GridMap = body as GridMap
				if(LayerUtility.check_any_bits_from_bitmask(gridMap.collision_layer, _collision_mask)):
					has_collided = true
			elif(body is Entity && !_previous_hits.has(body)):
				var entity: Entity = body as Entity
				if(LayerUtility.check_any_bits_from_bitmask(entity.collision_layer, _collision_mask)):
					has_collided = true
				if(LayerUtility.check_any_bits_from_bitmask(entity.collision_layer, _hit_mask)):
					entity.reduce_health(_ability_data.damage)
					entity.set_effect(_ability_data.effect_type_set)
					entity.remove_effect(_ability_data.effect_type_unset)
					entity.add_mana(_ability_data.mana_drain)
					_previous_hits.append(entity)
	return has_collided

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if(!_enabled):
		return

	if(_resolve_overlapping_bodies()):
		#if true, it has collided
		_init_hit_particles()
		_destroy()
		return

	if(_duration < Time.get_unix_time_from_system()):
		_destroy()
		return

	_character_body.velocity = _projectile_data.speed * -_character_body.global_basis.z
	_character_body.move_and_slide()
