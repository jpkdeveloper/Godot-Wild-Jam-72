class_name Enemy
extends Node3D

@export var animation_player: AnimationPlayer
@export var animation_tree: AnimationTree

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_tree.set("parameters/Action_State/transition_request", "Stationary")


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
