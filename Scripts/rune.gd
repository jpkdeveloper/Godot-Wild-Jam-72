class_name Rune
extends Node3D

enum RuneType {
	Dagaz = 1 << 0,
	Kenaz = 1 << 1,
	Raidho = 1 << 2,
	Eihwaz = 1 << 3,
	Laguz = 1 << 4,
	Thurisaz = 1 << 5,
	Isa = 1 << 6,
	Perthro = 1 << 7,
}

var spellbook: SpellBook
var is_active:bool = false

@export var _rune_type: RuneType
@export var _rune_mesh: MeshInstance3D
@export var _circle_mesh: MeshInstance3D

func _ready() -> void:
	_disable_emissions()

func toggle_rune() -> void:
	if(spellbook == null):
		return
	if(spellbook.toggle_bound_rune(self)):
		_enable_emissions()
	else:
		_disable_emissions()

func _enable_emissions() -> void:
	var material: StandardMaterial3D = _rune_mesh.get_active_material(0) as StandardMaterial3D
	material.emission_energy_multiplier = 1
	material = _circle_mesh.get_active_material(0) as StandardMaterial3D
	material.emission_energy_multiplier = 1

func _disable_emissions() -> void:
	var material: StandardMaterial3D = _rune_mesh.get_active_material(0) as StandardMaterial3D
	material.emission_energy_multiplier = 0
	material = _circle_mesh.get_active_material(0) as StandardMaterial3D
	material.emission_energy_multiplier = 0

func bind_rune_to_spellbook(spellbook: SpellBook) -> void:
	self.spellbook = spellbook

func get_rune_type() -> RuneType:
	return _rune_type
