class_name ProjectileAbilityData
extends AbilityData

@export var _speed: float = 5
@export var _duration: float = 10
@export var _pierces: bool = false

var speed: float:
	get:
		return _speed

var duration: float:
	get:
		return _duration

var pierces: bool:
	get:
		return _pierces
