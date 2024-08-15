class_name Enemy
extends CharacterBody3D

const SPEED = 13.0
const MOVEMENT_STOPPING_DISTANCE = 0.025
const MOVEMENT_DELAY_SECS = 1.0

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

var moving: bool = false
var target_grid_pos: Vector3i
var target_position: Vector3
var movement_delay_remaining: float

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
	if moving:
		if position.distance_to(target_position) > MOVEMENT_STOPPING_DISTANCE:
			position = position.move_toward(target_position, SPEED * delta)
		else:
			moving = false
			movement_delay_remaining = MOVEMENT_DELAY_SECS
			current_grid_location = target_grid_pos
			if has_path and next_point_path_idx >= len(point_path):
				has_path = false

	# Patrol logic
	if patrol_points:
		if not has_path:
			var current_patrol_point_idx = patrol_points[next_patrol_point_idx]
			next_patrol_point_idx = (next_patrol_point_idx + 1) % len(patrol_points)
			point_path = GameManager.current_level.grid.get_grid_path(current_grid_location, current_patrol_point_idx)
			next_point_path_idx = 0
			has_path = true
		if not moving:
			target_grid_pos = point_path[next_point_path_idx]
			next_point_path_idx += 1
			target_position = GameManager.current_level.grid.grid_index_to_world_position(target_grid_pos)
			look_at(target_position, Vector3.UP, true)
			moving = true

		if movement_delay_remaining > 0:
			movement_delay_remaining -= delta
			return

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
