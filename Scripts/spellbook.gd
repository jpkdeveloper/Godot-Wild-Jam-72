class_name SpellBook
extends Node

@export var _dagaz_rune: Rune
@export var _kenaz_rune: Rune
@export var _raidho_rune: Rune
@export var _eihwaz_rune: Rune
@export var _laguz_rune: Rune
@export var _thurisaz_rune: Rune
@export var _isa_rune: Rune
@export var _perthro_rune: Rune

var _rune_dict: Dictionary = {}

var _max_active_runes: int = 3
var _current_active_runes: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_dagaz_rune.bind_rune_to_spellbook(self)
	_kenaz_rune.bind_rune_to_spellbook(self)
	_raidho_rune.bind_rune_to_spellbook(self)
	_eihwaz_rune.bind_rune_to_spellbook(self)
	_laguz_rune.bind_rune_to_spellbook(self)
	_thurisaz_rune.bind_rune_to_spellbook(self)
	_isa_rune.bind_rune_to_spellbook(self)
	_perthro_rune.bind_rune_to_spellbook(self)

	_rune_dict = {
		_dagaz_rune: false,
		_kenaz_rune: false,
		_raidho_rune: false,
		_eihwaz_rune: false,
		_laguz_rune: false,
		_thurisaz_rune: false,
		_isa_rune: false,
		_perthro_rune: false
	}

func toggle_bound_rune(rune: Rune) -> bool:
	if(!_rune_dict.has(rune)):
		return false
	if(_rune_dict[rune] == true):
		_current_active_runes -= 1
		_rune_dict[rune] = false
		return false
	else:
		if(_max_active_runes > _current_active_runes):
			_current_active_runes += 1
			_rune_dict[rune] = true
			return true
		else:
			return false

func get_active_rune_mask() -> int:
	var rune_mask: int = 0
	for rune: Rune in _rune_dict.keys():
		var is_active: bool = _rune_dict[rune]
		if(is_active):
			rune_mask |= rune.get_rune_type()
	return rune_mask
