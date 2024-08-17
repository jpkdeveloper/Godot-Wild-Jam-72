class_name ProjectileTrap
extends Trap


@export var _fire_direction: MapUtility.Direction

func _physics_process(delta: float) -> void:
	if(current_cooldown < Time.get_unix_time_from_system()):
		var cell: Vector3i = GameManager.current_level.grid.world_to_grid_index(global_position)
		print("TRAP GLOBAL ", global_position)
		print("TRAP CELL ", cell)
		var ability: Ability = PrefabManager.try_get_ability_prefab(_ability)
		get_tree().get_root().add_child(ability)
		ability.init_ability(self, _fire_direction, cell, true)
		current_cooldown = _cooldown + Time.get_unix_time_from_system()
