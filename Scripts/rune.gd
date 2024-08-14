class_name Rune
extends Node3D

var spellbook: SpellBook
var is_active:bool = false

@export var rune_mesh: MeshInstance3D
@export var circle_mesh: MeshInstance3D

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
	var material: StandardMaterial3D = rune_mesh.get_active_material(0) as StandardMaterial3D
	material.emission_energy_multiplier = 1
	material = circle_mesh.get_active_material(0) as StandardMaterial3D
	material.emission_energy_multiplier = 1

func _disable_emissions() -> void:
	var material: StandardMaterial3D = rune_mesh.get_active_material(0) as StandardMaterial3D
	material.emission_energy_multiplier = 0
	material = circle_mesh.get_active_material(0) as StandardMaterial3D
	material.emission_energy_multiplier = 0

func bind_rune_to_spellbook(spellbook: SpellBook) -> void:
	self.spellbook = spellbook
