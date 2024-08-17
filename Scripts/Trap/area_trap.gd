class_name AreaTrap
extends Trap

@export_group("Variables")
@export var _damage: int = 1
@export var _attack_time: float = 1
@export var effect_type_set: EffectUtility.EffectType
@export var effect_type_unset: EffectUtility.EffectType

@export var _particles: GPUParticles3D
@export var _hitbox: Area3D
var _attack_cooldown: float

func _physics_process(delta: float) -> void:
	if(_current_cooldown < Time.get_unix_time_from_system()):
		_current_cooldown = _cooldown + Time.get_unix_time_from_system()
		_toggle_activate()
	elif(_activated && _attack_cooldown <  Time.get_unix_time_from_system()):
		_check_hits()

func _check_hits():
	_attack_cooldown = _attack_time + Time.get_unix_time_from_system()
	var hits: Array[Node3D] = _hitbox.get_overlapping_bodies()
	if(hits != null && hits.size() > 0):
		for hit in hits:
			if(hit is Entity):
				hit.reduce_health(_damage)
				hit.set_effect(effect_type_set)
				hit.remove_effect(effect_type_unset)

func _toggle_activate():
	_activated = !_activated
	if(_activated):
		_particles.emitting = true
	else:
		_particles.emitting = false
