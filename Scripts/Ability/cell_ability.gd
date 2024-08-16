class_name CellAbility
extends Ability

enum Area {
	Single = 0,
	Cross  = 1,
	Line = 2,
}

@export var area_type: Area

@export_group("Cell Persistence")
@export var persists: bool = false
@export var duration: float = 0
@export var tick_interval: float = 0

var current_duration: float = 0
var tick_cooldown: float = 0
var has_reoccured:  = false

func _ready() -> void:
	super()

func init_ability(facing_dir: MapUtility.Direction, cell: Vector3i, primary_cast: bool) -> void:
	super(facing_dir, cell, primary_cast)

	if(persists):
		duration = duration + Time.get_unix_time_from_system()

	if(!primary_cast || area_type == Area.Single):
		_single_area_behaviour()
	elif(area_type == Area.Cross):
		_cross_area_behaviour()
	else:
		_line_area_behaviour()

	enabled = true

func _single_area_behaviour():
	look_at(MapUtility.direction_vectors[starting_dir])
	global_position = GameManager.current_level.grid.grid_index_to_world_position(starting_cell)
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
	if(!enabled):
		return

	if(persists):
		if(duration < Time.get_unix_time_from_system()):
			_destroy()
			return

		elif(tick_cooldown < Time.get_unix_time_from_system()):
			tick_cooldown = tick_interval + Time.get_unix_time_from_system()
			_apply_hits()

	else:
		_apply_hits()
		_destroy()
