class_name AreaAbility
extends Ability

enum Area {
	Single = 0,
	Cross  = 1,
	Line = 2,
}

@export var _area_ability_data: AreaAbilityData:
	get:
		return _ability_data as AreaAbilityData

var _area_body: Area3D:
	get:
		return _body as Area3D

var _current_durration: float
var _current_tick_duration: float

func _ready() -> void:
	super()

func init_ability(node: Node3D, ability_data: AbilityData) -> void:

	super(node, ability_data)
	_area_body.collision_mask = LayerUtility.get_bitmask_from_bits(_area_ability_data.hit_layers)
	if(_area_ability_data.persists):
		_current_durration = _area_ability_data.duration + Time.get_unix_time_from_system()

	if(_area_ability_data.area_type == Area.Single):
		_single_area_behaviour()
	elif(_area_ability_data.area_type == Area.Cross):
		_cross_area_behaviour()
	else:
		_line_area_behaviour()

	_enabled = true

func _single_area_behaviour() -> void:
	_area_body.look_at(MapUtility.direction_vectors[_starting_dir])
	_area_body.global_position = GameManager.current_level.grid.grid_index_to_world_position(_starting_cell)
	_area_body.global_position.y = MapUtility.CELL_CENTER_OFFSET
	pass

func _cross_area_behaviour() -> void:
	pass

func _line_area_behaviour() -> void:
	pass

func _check_hits():
	var hits: Array[Node3D] = _area_body.get_overlapping_bodies()
	if(hits != null && hits.size() > 0):
		for hit in hits:
			if(hit is Entity):
				hit.reduce_health(_ability_data.damage)
				hit.set_effect(_ability_data.effect_type_set)
				hit.remove_effect(_ability_data.effect_type_unset)

				var entity = hit as Entity
				entity.add_mana(_ability_data.mana_drain)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if(!_enabled):
		return

	if(_area_ability_data.persists):
		if(_current_durration < Time.get_unix_time_from_system()):
			_destroy()
			return

		elif(_current_tick_duration < Time.get_unix_time_from_system()):
			_current_tick_duration = _area_ability_data.tick_interval + Time.get_unix_time_from_system()
			_check_hits()

	else:
		_check_hits()
		_destroy()
