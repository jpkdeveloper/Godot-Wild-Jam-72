class_name Staff
extends StaticBody3D

var spell_combinations = {}

@export var spark_ability_data: AbilityData
@export var chilling_touch_ability_data: AbilityData
@export var sap_ability_data: AbilityData
@export var cast_light_ability_data: AbilityData
@export var conjure_water_ability_data: AbilityData
@export var fireball_ability_data: AbilityData

func _ready() -> void:
	spell_combinations = {
		Rune.RuneType.Kenaz | Rune.RuneType.Thurisaz : spark_ability_data,
		Rune.RuneType.Laguz | Rune.RuneType.Isa : chilling_touch_ability_data,
		Rune.RuneType.Perthro | Rune.RuneType.Laguz : sap_ability_data,
		Rune.RuneType.Dagaz | Rune.RuneType.Raidho : cast_light_ability_data,
		Rune.RuneType.Dagaz | Rune.RuneType.Laguz : conjure_water_ability_data,
		Rune.RuneType.Thurisaz | Rune.RuneType.Raidho | Rune.RuneType.Kenaz : fireball_ability_data,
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

		var ability: Ability
		if(spell_combinations[rune_mask] is AreaAbilityData):
			ability = PrefabManager.get_area_ability_prefab()

		else:
			ability = PrefabManager.get_projectile_ability_prefab()

		GameManager.current_level.add_child(ability)
		ability.init_ability(entity, spell_combinations[rune_mask])

		return true

	return false
