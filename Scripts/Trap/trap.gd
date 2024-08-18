class_name Trap
extends Node3D

@export var _ability: PackedScene
@export var _cooldown: float = 5
@export var _start_delay: float = 5
var _current_cooldown: float = 0
var _enabled: bool = false
var _activated: bool = false

func _ready() -> void:
	_current_cooldown = _start_delay + Time.get_unix_time_from_system()
	_enabled = true
