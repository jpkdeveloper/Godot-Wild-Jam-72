class_name SpellBook
extends Node

@export var dagaz_rune: Rune
@export var kenaz_rune: Rune
@export var raidho_rune: Rune
@export var eihwaz_rune: Rune
@export var laguz_rune: Rune
@export var thurisaz_rune: Rune
@export var isa_rune: Rune
@export var perthro_rune: Rune

var rune_dict: Dictionary = {}

var max_active_runes: int = 3
var current_active_runes: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	dagaz_rune.bind_rune_to_spellbook(self)
	kenaz_rune.bind_rune_to_spellbook(self)
	raidho_rune.bind_rune_to_spellbook(self)
	eihwaz_rune.bind_rune_to_spellbook(self)
	laguz_rune.bind_rune_to_spellbook(self)
	thurisaz_rune.bind_rune_to_spellbook(self)
	isa_rune.bind_rune_to_spellbook(self)
	perthro_rune.bind_rune_to_spellbook(self)

	rune_dict = {
		dagaz_rune: false,
		kenaz_rune: false,
		raidho_rune: false,
		eihwaz_rune: false,
		laguz_rune: false,
		thurisaz_rune: false,
		isa_rune: false,
		perthro_rune: false
	}

func toggle_bound_rune(rune: Rune) -> bool:
	if(!rune_dict.has(rune)):
		return false
	if(rune_dict[rune] == true):
		current_active_runes -= 1
		rune_dict[rune] = false
		return false
	else:
		if(max_active_runes > current_active_runes):
			current_active_runes += 1
			rune_dict[rune] = true
			return true
		else:
			return false
