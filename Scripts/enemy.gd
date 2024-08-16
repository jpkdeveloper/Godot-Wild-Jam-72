class_name Enemy
extends CharacterBody3D

const MOVEMENT_SPEED = 13.0
const MOVEMENT_STOPPING_DISTANCE = 0.025
const MOVEMENT_DELAY_SECS = 0.8
const ROTATION_SPEED = 1.0
#const ROTATION_STOPPING_ANGLE = 2
const ROTATION_DELAY_SECS = 0.5

enum MovementState {
	None,
	Rotating,
	Moving,
}
var movement_state: MovementState = MovementState.None
var last_movement_state: MovementState = MovementState.None

var facing_dir: MapUtility.Direction

var current_grid_location: Vector3i
var patrol_points: PackedVector3Array = [
	Vector3(-1, 0, 12),
	Vector3( 3, 0, 12),
	Vector3( 3, 0, 9),
	Vector3(-1, 0, 9),
]
var next_patrol_point_idx: int = 0

var has_path: bool = false
var point_path: PackedVector3Array
var next_point_path_idx: int = 0

var target_grid_pos: Vector3i
var target_position: Vector3
var movement_delay_remaining: float = 0
var rotation_delay_remaining: float = 0

@export var animation_player: AnimationPlayer
@export var animation_tree: AnimationTree

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_tree.set("parameters/Action_State/transition_request", "Stationary")
	facing_dir = MapUtility.Direction.South
	look_at(position + MapUtility.direction_vectors[facing_dir], Vector3.UP)
	var new_pos: Vector3 = Vector3(position.x, 0, position.z)
	current_grid_location = GameManager.current_level.grid.world_to_grid_index(new_pos)

func _physics_process(delta):
	if movement_state == MovementState.None:
		var can_see_player = false
		if can_see_player:
			pass
		elif patrol_points:
			if has_path:
				if next_point_path_idx >= len(point_path):
					#print("Current path has ended")
					has_path = false
			if not has_path:
				#print("Getting a new path...")
				var current_patrol_point = patrol_points[next_patrol_point_idx]
				next_patrol_point_idx = (next_patrol_point_idx + 1) % len(patrol_points)
				if Vector3i(current_patrol_point) == current_grid_location:
					current_patrol_point = patrol_points[next_patrol_point_idx]
					next_patrol_point_idx = (next_patrol_point_idx + 1) % len(patrol_points)
				point_path = GameManager.current_level.grid.get_grid_path(current_grid_location, current_patrol_point)
				#print("path_target=%s path_len=%d" % [str(current_patrol_point), len(point_path)])
				next_point_path_idx = 0
				has_path = true
			target_grid_pos = point_path[next_point_path_idx]
			#print("target_node_idx=%d target_node_pos=%s" % [next_point_path_idx, str(target_grid_pos)])
			next_point_path_idx += 1
			target_position = GameManager.current_level.grid.grid_index_to_world_position(target_grid_pos)
			movement_state = MovementState.Rotating
			#print("State: Rotating")
		else:
			return

	if movement_state == MovementState.Rotating:
		if rotation_delay_remaining > 0:
			rotation_delay_remaining -= delta
			if rotation_delay_remaining <= 0:
				movement_state = MovementState.Moving
				#print("State: Moving")
		else:
			if position != target_position and (position - target_position).normalized() != Vector3.UP:
				#
				# TODO: Rotate over time
				#
				look_at(target_position, Vector3.UP, true)
			rotation_delay_remaining = ROTATION_DELAY_SECS

	if movement_state == MovementState.Moving:
		if movement_delay_remaining > 0:
			movement_delay_remaining -= delta
			if movement_delay_remaining <= 0:
				movement_state = MovementState.None
				#print("State: None")
		else:
			if position.distance_to(target_position) > MOVEMENT_STOPPING_DISTANCE:
				position = position.move_toward(target_position, MOVEMENT_SPEED * delta)
			else:
				movement_delay_remaining = MOVEMENT_DELAY_SECS
				current_grid_location = target_grid_pos

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _idle_animation():
	animation_tree.set("parameters/Action_State/transition_request", "Stationary")

func _attack_animation():
	animation_tree.set("parameters/Action_State/transition_request", "Stationary")
	animation_tree.set("parameters/Attack/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func _walk_animation():
	animation_tree.set("parameters/Action_State/transition_request", "Moving")
	animation_tree.set("parameters/Movement_State/transition_request", "Walking")

func _chase_animation():
	animation_tree.set("parameters/Action_State/transition_request", "Moving")
	animation_tree.set("parameters/Movement_State/transition_request", "Chasing")

func _rotate_animation():
	animation_tree.set("parameters/Action_State/transition_request", "Moving")
	animation_tree.set("parameters/Movement_State/transition_request", "Rotating")

func _death_animation():
	animation_tree.set("parameters/Action_State/transition_request", "Death")
