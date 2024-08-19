class_name AreaAbilityData
extends AbilityData

enum Area {
	Single = 0,
	Cross  = 1,
	Line = 2,
}

@export var _area_type: Area

@export_group("Area Persistence")
@export var _persists: bool = false
@export var _duration: float = 0
@export var _tick_interval: float = 0

var area_type: float:
	get:
		return _area_type

var persists: float:
	get:
		return _persists

var duration: float:
	get:
		return _duration

var tick_interval: float:
	get:
		return _tick_interval
