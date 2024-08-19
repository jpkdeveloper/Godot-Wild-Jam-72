#AutoLoad
#GameManager
extends Node

@export var _levels: Array[PackedScene]

var _current_level: Level
@export var current_level: Level:
	get:
		return _current_level
	set(value):
		_current_level = value

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	call_deferred("_deffered_ready")

func _deffered_ready() -> void:
	current_level = _levels[0].instantiate() as Level
	current_level.grid.init_grid()
	get_tree().root.add_child(_current_level)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
