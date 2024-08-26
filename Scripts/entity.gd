class_name Entity
extends CharacterBody3D

const FREEZE_ALPHA_DURATION: float = 1
const FREEZE_ALPHA: float = 0.8
const CHILLED_ALPHA: float = 0.2

enum MovementState {
	None,
	Moving,
	Rotating,
	Attacking
}

@export_group("Base Components")
@export var _skeleton_3D: Skeleton3D
@export var _entity_meshes: Array[MeshInstance3D]
@export var _shared_material: StandardMaterial3D

@export_group("Entity Stats")
@export var _default_health: int = 100
@export var _default_mana: int = 10
@export var _default_move_speed: float = 10

var _active_effects = {}

var _movement_state: MovementState = MovementState.None
var _last_movement_state: MovementState = MovementState.None

var _base_material: StandardMaterial3D
var _freeze_material: ShaderMaterial

var freeze_alpha_tween: Tween

var _burning_particles: Particle
var _poison_particles: Particle
var _drenched_particles: Particle

func _ready() -> void:

	_max_health = _default_health
	_current_health = _default_health

	_set_material_override(_entity_meshes)

	_burning_particles = PrefabManager.get_burning_particles_prefab()
	add_child(_burning_particles)
	_burning_particles.emitting = false

	_drenched_particles = PrefabManager.get_drenched_particles_prefab()
	add_child(_drenched_particles)
	_drenched_particles.emitting = false

func _physics_process(delta: float) -> void:
	_resolve_effect_durations()

var _burning_duration: float = 0
var _burning_interval_duration: float = 0
var _burning: bool = false
var burning: bool:
	get:
		return _burning
	set(value):
		if(value == true):
			if(chilled):
				chilled = false
			if(frozen):
				frozen = false
			if(drenched):
				return

			if(!_active_effects.has(EffectUtility.EffectType.BURNING)):
				_active_effects[EffectUtility.EffectType.BURNING] = func():
					_resolve_burning_effect()
			_burning_particles.emitting = true
			#refresh duration if true, already burning or not
			_burning_duration = EffectUtility.BURNING_DURATION \
			+ Time.get_unix_time_from_system()

			if(_burning == false):
				#if not already burning, set interval. Otherwise, don't reset the interval
				_burning_interval_duration = EffectUtility.BURNING_INTERVAL \
				+ Time.get_unix_time_from_system()
		else:
			if(_active_effects.has(EffectUtility.EffectType.BURNING)):
				_active_effects.erase(EffectUtility.EffectType.BURNING)
			_burning_particles.emitting = false
		_burning = value

var _poisoned_duration: float = 0
var _poisoned_interval_duration: float = 0
var _poisoned: bool = false
var poisoned: bool:
	get:
		return _poisoned
	set(value):
		if(value == true):
			if(!_active_effects.has(EffectUtility.EffectType.POISONED)):
				_active_effects[EffectUtility.EffectType.POISONED] = func():
					_resolve_poison_effect()
			_poison_particles.emitting = true
			#refresh duration if true, already burning or not
			_poisoned_duration = EffectUtility.POISON_DURATION \
			+ Time.get_unix_time_from_system()

			if(_burning == false):
				#if not already burning, set interval. Otherwise, don't reset the interval
				_poisoned_interval_duration = EffectUtility.POISON_INTERVAL \
				+ Time.get_unix_time_from_system()
		else:
			if(_active_effects.has(EffectUtility.EffectType.POISONED)):
				_active_effects.erase(EffectUtility.EffectType.POISONED)
			_poison_particles.emitting = false
		_poisoned = value

var _drench_duration: float = 0
var _drenched: bool = false
var drenched: bool:
	get:
		return _drenched
	set(value):
		if(value == true):
			if(frozen):
				return
			if(chilled):
				frozen = true
				return
			if(burning):
				burning = false

			elif(!_active_effects.has(EffectUtility.EffectType.DRENCHED)):
				_active_effects[EffectUtility.EffectType.DRENCHED] = func():
					_resolve_drenched_effect()
			_drenched_particles.emitting = true
			_drench_duration = EffectUtility.DRENCHED_DURATION \
			+ Time.get_unix_time_from_system()
		else:
			if(_active_effects.has(EffectUtility.EffectType.DRENCHED)):
				_active_effects.erase(EffectUtility.EffectType.DRENCHED)
			_drenched_particles.emitting = false
		_drenched = value

var _chilled_duration: float = 0
var _chilled: bool = false
var chilled: bool:
	get:
		return _chilled
	set(value):
		if(value == true):
			if(burning):
				burning = false
				return
			if(frozen):
				return
			if(drenched):
				frozen = true
				return
			if(!_active_effects.has(EffectUtility.EffectType.CHILLED)):
				_active_effects[EffectUtility.EffectType.CHILLED] = func():
					_resolve_chilled_effect()

			if freeze_alpha_tween:
				freeze_alpha_tween.kill()
			freeze_alpha_tween = create_tween()
			freeze_alpha_tween.tween_method( \
			_change_freeze_alpha, _get_freeze_alpha(), CHILLED_ALPHA, FREEZE_ALPHA_DURATION)

			_chilled_duration = EffectUtility.CHILL_DURATION \
			+ Time.get_unix_time_from_system()
		else:
			if(_active_effects.has(EffectUtility.EffectType.CHILLED)):
				_active_effects.erase(EffectUtility.EffectType.CHILLED)
			if(!frozen):
				if freeze_alpha_tween:
					freeze_alpha_tween.kill()
				freeze_alpha_tween = create_tween()
				freeze_alpha_tween.tween_method( \
				_change_freeze_alpha, _get_freeze_alpha(), 0, FREEZE_ALPHA_DURATION)
		_update_move_speed()
		_chilled = value

var _frozen_duration: float = 0
var _frozen: bool = false
var frozen: bool:
	get:
		return _frozen
	set(value):
		if(value == true):
			if(burning):
				burning = false
				return
			if(chilled):
				chilled = false
			if(drenched):
				drenched = false

			if(!_active_effects.has(EffectUtility.EffectType.FROZEN)):
				_active_effects[EffectUtility.EffectType.FROZEN] = func():
					_resolve_frozen_effect()
			if freeze_alpha_tween:
				freeze_alpha_tween.kill()
			freeze_alpha_tween = create_tween()
			freeze_alpha_tween.tween_method( \
			_change_freeze_alpha, _get_freeze_alpha(), FREEZE_ALPHA, FREEZE_ALPHA_DURATION)

			_frozen_duration = EffectUtility.FROZEN_DURATION \
			+ Time.get_unix_time_from_system()

		else:
			if(_active_effects.has(EffectUtility.EffectType.FROZEN)):
				_active_effects.erase(EffectUtility.EffectType.FROZEN)
			if freeze_alpha_tween:
				freeze_alpha_tween.kill()
			freeze_alpha_tween = create_tween()
			freeze_alpha_tween.tween_method( \
			_change_freeze_alpha, _get_freeze_alpha(), 0, FREEZE_ALPHA_DURATION)
		_frozen = value

var _stunned_duration: float = 0
var _stunned: bool = false
var stunned: bool:
	get:
		return _stunned
	set(value):
		_stunned = value
		if(value == true):
			_stunned_duration = EffectUtility.STUN_DURATION \
			+ Time.get_unix_time_from_system()

var _hasted_duration: float = 0
var _hasted: bool = false
var hasted: bool:
	get:
		return _hasted
	set(value):
		_hasted = value
		if(value == true):
			_hasted_duration = EffectUtility.HASTED_DURATION \
			+ Time.get_unix_time_from_system()
		_update_move_speed()

var _cloaked_duration: float = 0
var _cloaked: bool = false
var cloaked: bool:
	get:
		return _cloaked
	set(value):
		_cloaked = value
		if(value == true):
			_cloaked_duration = EffectUtility.CLOAKED_DURATION \
			+ Time.get_unix_time_from_system()

var _rejuvenating_duration: float = 0
var _rejuvenating_interval_duration: float = 0
var _rejuvenating: bool = false
var rejuvenating: bool:
	get:
		return _rejuvenating
	set(value):
		if(value == true):
			_rejuvenating_duration = EffectUtility.REJUVENATING_DURATION \
			+ Time.get_unix_time_from_system()
		if(_rejuvenating == false):
			_rejuvenating_interval_duration = EffectUtility.REJUVENATING_DURATION \
			+ Time.get_unix_time_from_system()
		_rejuvenating = value

var _max_health: int
var _current_health: int

func get_current_health() -> int:
	return _current_health

func get_max_health() -> int:
	return _max_health

func add_health(amount: int) -> void:
	_current_health += amount
	if(_current_health > _max_health):
		_current_health = _max_health

func add_max_health(amount: int) -> void:
	_max_health += amount
	_current_health += amount

func reduce_health(amount: int) -> void:
	_current_health -= amount
	if(_current_health <= 0):
		#die
		pass

var _max_mana: int
var _current_mana: int

func get_current_mana() -> int:
	return _current_mana

func get_max_mana() -> int:
	return _max_health

func add_mana(amount: int) -> void:
	_current_mana += amount
	if(_current_mana > _max_mana):
		_current_mana = _max_mana

func add_max_mana(amount: int) -> void:
	_max_mana += amount
	_current_mana += amount

func reduce_mana(amount: int) -> void:
	_current_mana -= amount
	if(_current_mana <= 0):
		_current_mana = 0
		pass

var _move_speed: float = 1
func get_move_speed() -> float:
	return _move_speed

func _update_move_speed() -> void:
	var new_movespeed: float = _default_move_speed
	if(_stunned || _frozen):
		new_movespeed = 0
		return

	if(_hasted):
		new_movespeed += (new_movespeed * EffectUtility.HASTED_INCREASE_PERCENT)

	if(_chilled):
		new_movespeed += -(new_movespeed * EffectUtility.CHILL_SLOW_PERCENT)

func set_effect(effect: EffectUtility.EffectType, toggle: bool) -> void:
	match effect:
		EffectUtility.EffectType.BURNING:
			burning = toggle
		EffectUtility.EffectType.POISONED:
			poisoned = toggle
		EffectUtility.EffectType.DRENCHED:
			drenched = toggle
		EffectUtility.EffectType.CHILLED:
			chilled = toggle
		EffectUtility.EffectType.FROZEN:
			frozen = toggle
		EffectUtility.EffectType.STUNNED:
			stunned = toggle
		EffectUtility.EffectType.HASTED:
			hasted = toggle
		EffectUtility.EffectType.CLOAKED:
			cloaked = toggle
		EffectUtility.EffectType.REJUVENATING:
			rejuvenating = toggle

func _resolve_burning_effect() -> void:
	if(_burning_duration < Time.get_unix_time_from_system()):
		burning = false
	elif(_burning_interval_duration < Time.get_unix_time_from_system()):
		reduce_health(EffectUtility.BURNING_DAMAGE)
		_burning_interval_duration = EffectUtility.BURNING_INTERVAL \
		+ Time.get_unix_time_from_system()

func _resolve_poison_effect() -> void:
	if(_poisoned_duration < Time.get_unix_time_from_system()):
		poisoned = false
	elif(_poisoned_interval_duration > Time.get_unix_time_from_system()):
		reduce_health(EffectUtility.POISON_DAMAGE)
		_poisoned_interval_duration = EffectUtility.POISON_INTERVAL \
		+ Time.get_unix_time_from_system()

func _resolve_drenched_effect() -> void:
	if(_drench_duration < Time.get_unix_time_from_system()):
		drenched = false

func _resolve_chilled_effect() -> void:
	if(_chilled_duration < Time.get_unix_time_from_system()):
		chilled = false

func _resolve_frozen_effect() -> void:
	if(_frozen_duration < Time.get_unix_time_from_system()):
		frozen = false

func _resolve_stunned_effect() -> void:
	if(_stunned_duration < Time.get_unix_time_from_system()):
		stunned = false

func _resolve_hasted_effect() -> void:
	if(_hasted_duration < Time.get_unix_time_from_system()):
		hasted = false

func _resolve_cloaked_effect() -> void:
	if(_cloaked_duration < Time.get_unix_time_from_system()):
		cloaked = false

func _resolve_rejuvenating_effect() -> void:
	if(_rejuvenating_duration < Time.get_unix_time_from_system()):
		rejuvenating = false
	elif(_rejuvenating_interval_duration > Time.get_unix_time_from_system()):
		add_health(EffectUtility.REJUVENATING_AMOUNT)
		_rejuvenating_interval_duration = EffectUtility.REJUVENATING_DURATION \
		+ Time.get_unix_time_from_system()

func _resolve_effect_durations() -> void:
	for effect_func in _active_effects.values():
		if effect_func:
			effect_func.call()

func _set_material_override(meshes: Array[MeshInstance3D]) -> void:
		_base_material = _shared_material.duplicate() as Material
		_freeze_material = _base_material.get_next_pass()

		for mesh:MeshInstance3D in meshes:
			mesh.set_surface_override_material(0, _base_material)

func _get_freeze_alpha() -> float:
	return _freeze_material.get_shader_parameter("Alpha")

func _change_freeze_alpha(alpha: float):
	_freeze_material.set_shader_parameter("Alpha", alpha)

func _set_material_color(color: Color):
	_base_material.albedo_color = color

func _undo_material_color():
	_base_material.albedo_color = _shared_material.albedo_color
