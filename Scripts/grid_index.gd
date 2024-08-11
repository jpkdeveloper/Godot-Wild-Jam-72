class_name GridIndex
extends RefCounted

var ground: bool
var occupied: bool

var x_wall: bool
var z_wall: bool
var x_door: bool
var z_door: bool

func _init(
	ground: bool = false,
	occupied: bool = false,
	x_wall: bool = false,
	z_wall: bool = false,
	x_door: bool = false,
	z_door: bool = false) -> void:

	self.ground = ground
	self.occupied = occupied
	self.x_wall = x_wall
	self.z_wall = z_wall
	self.x_door = x_door
	self.z_door = z_door
