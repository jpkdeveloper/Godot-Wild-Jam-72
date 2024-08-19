class_name Particle
extends GPUParticles3D

const DESTROY_DELAY: float = 5

var enabled: bool = false
var destroyed: bool = false

func _ready() -> void:
	emitting = true
	enabled = true

func destroy(linger_time: float) -> void:
	if(destroyed):
		return
	destroyed = true
	enabled = false
	self.reparent(get_tree().get_root())
	await get_tree().create_timer(linger_time).timeout
	emitting = false
	await get_tree().create_timer(DESTROY_DELAY).timeout
	queue_free()

func update_position(world_pos: Vector3) -> void:
	global_position = world_pos

func update_direction(dir: Vector3) -> void:
	look_at(dir)
