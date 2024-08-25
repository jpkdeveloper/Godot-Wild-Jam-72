class_name Enemy
extends Entity

const MOVEMENT_SPEED: float = 13.0
const MOVEMENT_STOPPING_DISTANCE: float = 0.025
const MOVEMENT_DELAY_SECS: float = 0.6
#const ROTATION_SPEED: float = 1.0
#const ROTATION_STOPPING_ANGLE: float = 4
const ROTATION_DELAY_SECS: float = 0.4
const AGGRO_RANGE_SQUARES: int = 2
const ATTACK_RANGE_SQUARES: int = 1
const ATTACK_DELAY_SECS: float = 1
const ENEMY_LAYER_BIT: int = 12


@onready var player: Player = get_parent().get_node("Player")

var facing_dir: MapUtility.Direction

var current_grid_location: Vector3i
var patrol_points: PackedVector3Array = [
	Vector3(2, 0, 2),
	Vector3(-3, 0, 2),
]
var next_patrol_point_idx: int = 0

var has_path: bool = false
var point_path: PackedVector3Array
var next_point_path_idx: int = 0

var target_grid_pos: Vector3i
var target_position: Vector3
var movement_delay_remaining: float = 0
var rotation_delay_remaining: float = 0
var attack_delay_remaining: float = 0

var chasing_player: bool = false
var attacking_player: bool = false
var just_lost_aggro: bool = false
var moving_to_last_player_pos: bool = false
var last_player_pos: Vector3i = Vector3i(-1, -1, -1)

@export var animation_player: AnimationPlayer
@export var animation_tree: AnimationTree

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	animation_tree.set("parameters/Action_State/transition_request", "Stationary")
	facing_dir = MapUtility.Direction.South
	look_at(position + MapUtility.direction_vectors[facing_dir], Vector3.UP)
	var new_pos: Vector3 = Vector3(position.x, 0, position.z)
	current_grid_location = GameManager.current_level.grid.world_to_grid_index(new_pos)

	var cell: GridCell = GameManager.current_level.grid.get_grid_cell(current_grid_location.x, current_grid_location.z)
	cell.occupied = true

func _player_in_aggro_range() -> bool:
	return current_grid_location.distance_to(player.current_grid_location) <= AGGRO_RANGE_SQUARES

func _player_in_los() -> bool:
	var ray_length: float = 1000
	var from: Vector3 = Vector3(position.x, 1, position.z)
	var to: Vector3 = Vector3(player.position.x, 1, player.position.z)
	return _raycast_hit_player(from, to, ray_length)

func _player_in_direct_los() -> bool:
	var ray_length: float = 1000
	var from: Vector3 = Vector3(position.x, 1, position.z)
	var to: Vector3 = from + (global_transform.basis.z * ray_length)
	return _raycast_hit_player(from, to, ray_length)

func _player_is_in_dir(dir: MapUtility.Direction, num_cells: int) -> bool:
	var grid_pos: Vector3i = current_grid_location
	for i: int in range(num_cells):
		grid_pos = GameManager.current_level.grid.get_next_index_from_dir(grid_pos, facing_dir)
		#print("pos=%s player=%s" % [grid_pos, player.current_grid_location])
		if grid_pos == player.current_grid_location:
			# Player is on this cell
			return true
		if not GameManager.current_level.grid.check_boundary_from_dir(grid_pos, facing_dir):
			# Can't path any further in this direction so exit early
			return false
	return false

func _raycast_hit_player(from: Vector3, to: Vector3, length: float) -> bool:
	var ray_origin: Vector3 = from
	var ray_end: Vector3 = to
	var ray_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	ray_query.collide_with_bodies = true
	ray_query.collision_mask = ~(1 << ENEMY_LAYER_BIT)
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var result: Dictionary = space_state.intersect_ray(ray_query)

	if result.size() > 0:
		DrawLine3D.DrawLine(from, result.position, Color(0, 0, 1), 1.5)
		if result.collider is Player:
			return true
	return false

func _get_next_patrol_point() -> Vector3i:
	var current_patrol_point: Vector3i = Vector3i(patrol_points[next_patrol_point_idx])
	next_patrol_point_idx = (next_patrol_point_idx + 1) % len(patrol_points)
	if current_patrol_point == current_grid_location:
		current_patrol_point =  Vector3i(patrol_points[next_patrol_point_idx])
		next_patrol_point_idx = (next_patrol_point_idx + 1) % len(patrol_points)
	return current_patrol_point

func _set_path_to(target: Vector3i) -> bool:
	point_path = GameManager.current_level.grid.get_grid_path(current_grid_location, target)
	#print("path_target=%s path_len=%d" % [str(current_patrol_point), len(point_path)])
	next_point_path_idx = 0
	return len(point_path) > 1

func _set_next_path_target() -> void:
	Engine.get_main_loop().process_frame
	target_grid_pos = point_path[next_point_path_idx]
	#print("target_node_idx=%d target_node_pos=%s" % [next_point_path_idx, str(target_grid_pos)])
	next_point_path_idx += 1
	target_position = GameManager.current_level.grid.grid_index_to_world_position(target_grid_pos)

func _manhattan_distance(a: Vector3i, b: Vector3i) -> float:
	return abs(a.x - b.x) + abs(a.z - b.z)

func _physics_process(delta: float) -> void:
	super(delta)
	if _movement_state == MovementState.None:
		var can_see_player: bool = (_player_in_aggro_range() and _player_in_los()) or _player_in_direct_los()
		if chasing_player:
			if not can_see_player:
				chasing_player = false
		elif can_see_player:
			has_path = _set_path_to(player.current_grid_location)
			if has_path:
				last_player_pos = player.current_grid_location
				chasing_player = true
			else:
				print_debug("Failed to get path to %s" % player.current_grid_location)

		if chasing_player:
			if player.current_grid_location != last_player_pos:
				has_path = _set_path_to(player.current_grid_location)
				if not has_path:
					print_debug("Failed to get path to %s" % last_player_pos)
					return
				last_player_pos = player.current_grid_location
			elif next_point_path_idx < len(point_path):
				_set_next_path_target()
			_movement_state = MovementState.Rotating
		elif moving_to_last_player_pos:
			if just_lost_aggro:
				has_path = _set_path_to(last_player_pos)
				just_lost_aggro = false
				if not has_path:
					print_debug("Failed to get path to %s" % last_player_pos)
			elif next_point_path_idx >= len(point_path):
				moving_to_last_player_pos = false
			else:
				_set_next_path_target()
				_movement_state = MovementState.Rotating
		elif patrol_points:
			if has_path:
				if next_point_path_idx >= len(point_path):
					#print("Current path has ended")
					has_path = false
			if not has_path:
				#print("Getting a new path...")
				var next_patrol_point: Vector3 = _get_next_patrol_point()
				has_path = _set_path_to(next_patrol_point)
				if not has_path:
					print_debug("Failed to get path to %s" % next_patrol_point)
					return
			_set_next_path_target()
			_movement_state = MovementState.Rotating
			#print("State: Rotating")

	if _movement_state == MovementState.Rotating:
		if rotation_delay_remaining > 0:
			rotation_delay_remaining -= delta
			if rotation_delay_remaining <= 0:
				if chasing_player and _manhattan_distance(current_grid_location, player.current_grid_location) <= 1:
					_movement_state = MovementState.Attacking
					#print("State: Attacking")
				else:
					var cell: GridCell = GameManager.current_level.grid.get_grid_cell(target_grid_pos.x, target_grid_pos.z)
					if cell.occupied:
						_movement_state = MovementState.None
						#print("State: None")
					else:
						cell.occupied = true
						_movement_state = MovementState.Moving
						#print("State: Moving")
		else:
			if position != target_position and (position - target_position).normalized() != Vector3.UP:
				#
				# TODO: Rotate over time
				#
				look_at(target_position, Vector3.UP, true)
			#
			# TODO: Update facing direction
			#
			rotation_delay_remaining = ROTATION_DELAY_SECS

	if _movement_state == MovementState.Moving:
		if movement_delay_remaining > 0:
			movement_delay_remaining -= delta
			if movement_delay_remaining <= 0:
				_movement_state = MovementState.None
				#print("State: None")
		else:
			if GameManager.current_level.grid.world_to_grid_index(position) != current_grid_location:
				var cell: GridCell = GameManager.current_level.grid.get_grid_cell(current_grid_location.x, current_grid_location.z)
				cell.occupied = false
				#print("Enemy moved from %s to %s" % [str(current_grid_location), str(target_grid_pos)])
				current_grid_location = target_grid_pos
			if position.distance_to(target_position) > MOVEMENT_STOPPING_DISTANCE:
				position = position.move_toward(target_position, MOVEMENT_SPEED * delta)
			else:
				movement_delay_remaining = MOVEMENT_DELAY_SECS

	if _movement_state == MovementState.Attacking:
		if attack_delay_remaining > 0:
			attack_delay_remaining -= delta
		if attack_delay_remaining <= 0:
			if _manhattan_distance(current_grid_location, player.current_grid_location) > 1 or not _player_in_los():
				just_lost_aggro =  true
				moving_to_last_player_pos = true
				_movement_state = MovementState.None
			elif not _player_is_in_dir(facing_dir, ATTACK_RANGE_SQUARES):
				_movement_state = MovementState.None
				return
			#
			print("TODO: Attack player")
			#
			attack_delay_remaining = ATTACK_DELAY_SECS

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _idle_animation() -> void:
	animation_tree.set("parameters/Action_State/transition_request", "Stationary")

func _attack_animation() -> void:
	animation_tree.set("parameters/Action_State/transition_request", "Stationary")
	animation_tree.set("parameters/Attack/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func _walk_animation() -> void:
	animation_tree.set("parameters/Action_State/transition_request", "Moving")
	animation_tree.set("parameters/Movement_State/transition_request", "Walking")

func _chase_animation() -> void:
	animation_tree.set("parameters/Action_State/transition_request", "Moving")
	animation_tree.set("parameters/Movement_State/transition_request", "Chasing")

func _rotate_animation() -> void:
	animation_tree.set("parameters/Action_State/transition_request", "Moving")
	animation_tree.set("parameters/Movement_State/transition_request", "Rotating")

func _death_animation() -> void:
	animation_tree.set("parameters/Action_State/transition_request", "Death")
