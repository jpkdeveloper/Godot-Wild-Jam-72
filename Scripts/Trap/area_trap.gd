class_name AreaTrap
extends Trap

@export var _area_ability_data: AreaAbilityData
var _attack_cooldown: float

func _ready() -> void:
	super()
	_ability_data = _area_ability_data

func _physics_process(delta: float) -> void:
	if(_current_cooldown < Time.get_unix_time_from_system()):
		_current_cooldown = _cooldown + Time.get_unix_time_from_system()
		#var ability: AreaAbility = PrefabManager.get_area_ability_prefab() as AreaAbility
		#get_tree().get_root().add_child(ability)
		#ability.init_ability(self, _area_ability_data)
