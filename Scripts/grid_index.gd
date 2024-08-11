class_name GridIndex
extends RefCounted

var ground: bool = false;
var occupied: bool = false;

var x_wall: bool = false;
var z_wall: bool = false;
var x_door: bool = false;
var z_door: bool = false;

func _init(
	_ground: bool,
	_occupied: bool,
	_x_wall: bool,
	_z_wall: bool,
	_x_door: bool,
	_z_door: bool) -> void:

	ground = _ground
	occupied = _occupied
	x_wall = _x_wall
	z_wall = _z_wall
	x_door = _x_door
	z_door = _z_door
