class_name GridCell
extends RefCounted

var ground: bool = false;
var x_wall: bool = false;
var z_wall: bool = false;

var x_door: Door = null;
var z_door: Door = null;

var occupied: bool = false;

func _init() -> void:
	pass
