#LayerUtility
#Autoload
extends Node

#Layers and Behaviours
enum Layer {
	None = 0,
	Wall = 1 << 0,
	Door = 1 << 1,
	Blockade = 1 << 2,
	Player = 1 << 11,
	Enemy = 1 << 12,
	Ability = 1 << 19,
	Item = 1 << 20,
}

var bit_to_layer_name_dict: Dictionary = {
	Layer.None: "None",
	Layer.Wall: "Wall",
	Layer.Door: "Door",
	Layer.Blockade: "Blockade",
	Layer.Player: "Player",
	Layer.Enemy: "Enemy",
	Layer.Ability: "Ability",
	Layer.Item: "Item"
}

var layer_name_to_bit_dict: Dictionary = {}

func _ready() -> void:
	for key: Layer in bit_to_layer_name_dict:
		var value: String = bit_to_layer_name_dict[key]
		layer_name_to_bit_dict[value] = key

#Returns the layer from a single set bit
func get_layer_name_from_bit(bit: int) -> String:
	if bit_to_layer_name_dict.has(bit):
		return bit_to_layer_name_dict[bit]
	else:
		return "None"

#Returns the bit from a layer
func get_bit_from_layer_name(layer_name: String) -> int:
	if layer_name_to_bit_dict.has(layer_name):
		return layer_name_to_bit_dict[layer_name]
	else:
		return 0

func get_bitmask_from_layer_names(layer_names_to_combine: Array) -> int:
	var combined_bitmask: int = 0
	for layer_name: String in layer_names_to_combine:
		if layer_name_to_bit_dict.has(layer_name):
			combined_bitmask |= layer_name_to_bit_dict.get(layer_name)
	return combined_bitmask

func get_bitmask_from_bits(bits_to_combine: Array) -> int:
	var combined_bitmask: int = 0
	for bit: int in bits_to_combine:
		#if bit_to_layer_name_dict.has(bit):
		combined_bitmask |= bit
	return combined_bitmask

#If all bits are set return true, else return false
func check_all_bits_from_bitmask(bits_to_compare: int, bitmask_to_check: int) -> bool:
	return (bits_to_compare & bitmask_to_check) == bitmask_to_check

#If any bits are set return true, else return false
func check_any_bits_from_bitmask(bits_to_compare: int, bitmask_to_check: int) -> bool:
	return (bits_to_compare & bitmask_to_check) != 0
