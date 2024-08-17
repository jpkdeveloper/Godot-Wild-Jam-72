class_name Staff
extends StaticBody3D

var spell_combinations = {
	Rune.RuneType.Kenaz | Rune.RuneType.Thurisaz : "Spark_Ability",
	Rune.RuneType.Laguz | Rune.RuneType.Isa : "Chilling_Touch_Ability",
	Rune.RuneType.Perthro | Rune.RuneType.Laguz : "Sap_Ability",
	Rune.RuneType.Dagaz | Rune.RuneType.Raidho : "Cast_Light_Ability",
	Rune.RuneType.Dagaz | Rune.RuneType.Laguz : "Conjure_Water_Ability",
	Rune.RuneType.Thurisaz | Rune.RuneType.Raidho | Rune.RuneType.Kenaz : "Fireball_Ability",
}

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

		var ability: Ability = PrefabManager.try_get_ability_prefab(spell_combinations[rune_mask])

		if(ability == null):
			return false

		get_tree().get_root().add_child(ability)
		print("CELL IS: ", cell)
		print("direction IS: ", direction)
		ability.init_ability(entity, direction, cell, true)

		return true
	return false
