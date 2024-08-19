class_name ProjectileTrap
extends Trap

@export var _projectile_ability_data: ProjectileAbilityData

func _ready() -> void:
	super()
	_ability_data = _projectile_ability_data

func _physics_process(delta: float) -> void:
	if(_current_cooldown < Time.get_unix_time_from_system()):
		var cell: Vector3i = GameManager.current_level.grid.world_to_grid_index(global_position)
		var direction: MapUtility.Direction = MapUtility.get_closest_direction(-global_transform.basis.z)
		var ability: ProjectileAbility = PrefabManager.get_projectile_ability_prefab() as ProjectileAbility
		get_tree().get_root().add_child(ability)
		ability.init_ability(self, _projectile_ability_data)
		_current_cooldown = _cooldown + Time.get_unix_time_from_system()
