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

@export var spark_ability: AbilityData
@export var chilling_touch_ability: AbilityData
@export var sap_ability: AbilityData
@export var cast_light_ability: AbilityData
@export var conjure_water_ability: AbilityData
@export var fireball_ability: AbilityData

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

		var ability: Ability
		if(spell_combinations[rune_mask] == AreaAbilityData):
			ability = PrefabManager.get_area_ability_prefab()

		else:
			ability = PrefabManager.get_projectile_ability_prefab()

		get_tree().get_root().add_child(ability)
		ability.init_ability(entity, spell_combinations[rune_mask])

		return true

	return false
