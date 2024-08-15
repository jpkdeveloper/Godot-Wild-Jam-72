class_name Particle
extends GPUParticles3D

var enabled: bool = false
var destroyed: bool = false

func _ready() -> void:
	emitting = false

func init_particle(pos: Vector3) -> void:
	if(destroyed || enabled):
		return

	global_position = pos
	emitting = true
	enabled = true

func destroy(linger_time: float) -> void:
	if(destroyed):
		return

	destroyed = true
	enabled = false
	await get_tree().create_timer(linger_time).timeout
	queue_free()

func update_orientation(world_pos: Vector3, dir: Vector3):
	global_position = world_pos
	look_at(dir)
