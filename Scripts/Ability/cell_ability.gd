class_name CellAbility
extends Ability

enum Area {
	Single = 0,
	Cross  = 1,
	Line = 2,
}

@export var _area_type: Area

@export_group("Cell Persistence")
@export var _persists: bool = false
@export var _duration: float = 0
@export var _tick_interval: float = 0

var _current_duration: float = 0
var _tick_cooldown: float = 0
var _has_reoccured:  = false

func _ready() -> void:
	super()

func init_ability(
	entity: Entity,
	facing_dir: MapUtility.Direction,
	cell: Vector3i,
	primary_cast: bool) -> void:
	super(entity, facing_dir, cell, primary_cast)

	if(_persists):
		_duration += Time.get_unix_time_from_system()

	if(!primary_cast || _area_type == Area.Single):
		_single_area_behaviour()
	elif(_area_type == Area.Cross):
		_cross_area_behaviour()
	else:
		_line_area_behaviour()

	_enabled = true

func _single_area_behaviour():
	look_at(MapUtility.direction_vectors[_starting_dir])
	global_position = GameManager.current_level.grid.grid_index_to_world_position(_starting_cell)
	global_position.y = MapUtility.CELL_CENTER_OFFSET
	pass

func _cross_area_behaviour():
	pass

func _line_area_behaviour():
	pass

func _apply_hits():
	pass
	#var hits: Array[Node3D] = hitbox.get_overlapping_bodies()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if(!_enabled):
		return

	if(_persists):
		if(_duration < Time.get_unix_time_from_system()):
			_destroy()
			return

		elif(_tick_cooldown < Time.get_unix_time_from_system()):
			_tick_cooldown = _tick_interval + Time.get_unix_time_from_system()
			_apply_hits()

	else:
		_apply_hits()
		_destroy()
