class_name Staff
extends StaticBody3D

var spell_combinations = {
	Rune.RuneType.Kenaz | Rune.RuneType.Thurisaz : spark_ability,
	Rune.RuneType.Laguz | Rune.RuneType.Isa : chilling_touch_ability,
	Rune.RuneType.Perthro | Rune.RuneType.Laguz : sap_ability,
	Rune.RuneType.Dagaz | Rune.RuneType.Raidho : cast_light_ability,
	Rune.RuneType.Dagaz | Rune.RuneType.Laguz : conjure_water_ability,
	Rune.RuneType.Thurisaz | Rune.RuneType.Raidho | Rune.RuneType.Kenaz : fireball_ability,
}

@export var spark_ability: PackedScene
@export var chilling_touch_ability: PackedScene
@export var sap_ability: PackedScene
@export var cast_light_ability: PackedScene
@export var conjure_water_ability: PackedScene
@export var fireball_ability: PackedScene

func try_cast_spell(
	entity: Entity,
	cell: Vector3i,
	direction: MapUtility.Direction,
	rune_mask: int) -> bool:

	if(spell_combinations.has(rune_mask)):

		'''
		for key in spell_combinations.keys():
			print("Key: ", key)
		'''

		var ability: Ability = spell_combinations[rune_mask].instantiate() as Ability

		if(ability == null):
			return false

		get_tree().get_root().add_child(ability)
		print("CELL IS: ", cell)
		print("direction IS: ", direction)
		ability.init_ability(entity, direction, cell, true)

		return true
	return false
