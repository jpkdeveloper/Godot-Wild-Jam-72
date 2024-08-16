class_name Particle
extends GPUParticles3D

var enabled: bool = false
var destroyed: bool = false

func _ready() -> void:
	emitting = false

func init_particle() -> void:
	if(destroyed || enabled):
		return

	emitting = true
	enabled = true

func destroy(linger_time: float, detach_pos: Vector3) -> void:
	var root = get_tree().get_root()
	get_parent().remove_child(self)
	root.add_child(self)
	global_position = detach_pos
	if(destroyed):
		return

	emitting = false
	destroyed = true
	enabled = false
	await get_tree().create_timer(linger_time).timeout
	queue_free()

func update_orientation(world_pos: Vector3, dir: Vector3):
	global_position = world_pos
	look_at(dir)
