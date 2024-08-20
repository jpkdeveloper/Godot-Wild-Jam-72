class_name Particle
extends GPUParticles3D

const DESTROY_DELAY: float = 5
@export var linger_time: float = 2
@export var fadeout_time: float = 2

var enabled: bool = false
var destroyed: bool = false

func _ready() -> void:
	emitting = true
	enabled = true

func detach() -> void:
	if(GameManager.current_level != null):
		self.reparent(GameManager.current_level)

func destroy() -> void:
	if(destroyed):
		return
	destroyed = true
	enabled = false
	await get_tree().create_timer(linger_time).timeout
	emitting = false
	await get_tree().create_timer(fadeout_time).timeout
	queue_free()


func update_position(world_pos: Vector3) -> void:
	global_position = world_pos

func update_direction(dir: Vector3) -> void:
	look_at(dir)
