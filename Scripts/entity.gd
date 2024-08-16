class_name Entity
extends CharacterBody3D

@export_group("Entity Stats")
@export var _default_health: int = 10
@export var _default_mana: int = 10
@export var _default_move_speed: float = 10

var _burning_duration: float = 0
var _burning_interval_duration: float = 0
var _burning: bool = false
var burning: bool:
	get:
		return _burning
	set(value):
		if(value == true):
			#refresh duration if true, already burning or not
			_burning_duration = EffectUtility.BURNING_DURATION \
			+ Time.get_unix_time_from_system()
		if(_burning == false):
			#if not already burning, set interval. Otherwise, don't reset the interval
			_burning_interval_duration = EffectUtility.BURNING_INTERVAL \
			+ Time.get_unix_time_from_system()
		_burning = value

var _poisoned_duration: float = 0
var _poisoned_interval_duration: float = 0
var _poisoned: bool = false
var poisoned: bool:
	get:
		return _poisoned
	set(value):
		if(value == true):
			_poisoned_duration = EffectUtility.POISON_DURATION \
			+ Time.get_unix_time_from_system()
		if(_poisoned == false):
			_poisoned_interval_duration = EffectUtility.POISON_DURATION \
			+ Time.get_unix_time_from_system()
		_poisoned = value

var _drench_duration: float = 0
var _drenched: bool = false
var drenched: bool:
	get:
		return _drenched
	set(value):
		_drenched = value
		if(value == true):
			_drench_duration = EffectUtility.DRENCHED_DURATION \
			+ Time.get_unix_time_from_system()

var _chilled_duration: float = 0
var _chilled: bool = false
var chilled: bool:
	get:
		return _chilled
	set(value):
		_chilled = value
		if(value == true):
			_chilled_duration = EffectUtility.CHILL_DURATION \
			+ Time.get_unix_time_from_system()
		_update_move_speed()

var _frozen_duration: float = 0
var _frozen: bool = false
var frozen: bool:
	get:
		return _frozen
	set(value):
		_frozen = value
		if(value == true):
			_chilled_duration = EffectUtility.FROZEN_DURATION \
			+ Time.get_unix_time_from_system()
		_update_move_speed()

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
		_update_move_speed()

var _max_health: int
var _current_health: int

func get_current_health() -> int:
	return _current_health

func get_current_mana() -> int:
	return _current_mana

func add_health(amount: int):
	_current_health += amount
	if(_current_health > _max_health):
		_current_health = _max_health

func reduce_health(amount: int):
	_current_health -= amount
	if(_current_health <= 0):
		#die
		pass

var _max_mana: int
var _current_mana: int

func add_mana(amount: int):
	_current_mana += amount
	if(_current_mana > _max_mana):
		_current_mana = _max_mana

func reduce_mana(amount: int):
	_current_mana -= amount
	if(_current_mana <= 0):
		_current_mana = 0
		pass

var _move_speed: float = 1
func get_move_speed() -> float:
	return _move_speed

func _update_move_speed():
	var new_movespeed: float = _default_move_speed
	if(_stunned || _frozen):
		new_movespeed = 0
	elif(_chilled):
		new_movespeed += -(new_movespeed * EffectUtility.CHILL_SLOW_PERCENT)

func _resolve_effect_durations():
	if(burning):
		if(_burning_duration < Time.get_unix_time_from_system()):
			burning = false
		elif(_burning_interval_duration > Time.get_unix_time_from_system()):
			reduce_health(EffectUtility.BURNING_DAMAGE)
			_burning_interval_duration = EffectUtility.BURNING_INTERVAL \
			+ Time.get_unix_time_from_system()
	if(poisoned):
		if(_poisoned_duration < Time.get_unix_time_from_system()):
			poisoned = false
		elif(_poisoned_interval_duration > Time.get_unix_time_from_system()):
			reduce_health(EffectUtility.POISON_DAMAGE)
			_poisoned_interval_duration = EffectUtility.POISON_INTERVAL \
			+ Time.get_unix_time_from_system()
	if(drenched):
		if(_drench_duration < Time.get_unix_time_from_system()):
			drenched = false
	if(chilled):
		if(_chilled_duration < Time.get_unix_time_from_system()):
			chilled = false
	if(frozen):
		if(_frozen_duration < Time.get_unix_time_from_system()):
			frozen = false
	if(stunned):
		if(_stunned_duration < Time.get_unix_time_from_system()):
			stunned = false
	pass
