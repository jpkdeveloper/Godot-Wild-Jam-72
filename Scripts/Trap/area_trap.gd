class_name AreaTrap
extends Trap

@export var _particles: GPUParticles3D
@export var _hitbox: Area3D
var _attack_cooldown: float

func _physics_process(delta: float) -> void:
	if(_current_cooldown < Time.get_unix_time_from_system()):
		_current_cooldown = _cooldown + Time.get_unix_time_from_system()
		var ability: Ability = _ability.instantiate() as Ability
