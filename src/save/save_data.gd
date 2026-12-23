extends RefCounted
class_name SaveData
## Estrutura versionada do progresso. Não contém lógica de I/O.

const CURRENT_VERSION := 1

var version: int = CURRENT_VERSION
var level: int = 1
var xp: int = 0
var starter_id: StringName = &""
var owned_characters: Array = []
var unlocked_worlds: Array = [1]
var completed_missions: Array = []
var inventory: Dictionary = {}
var resources: Dictionary = {}
var claimed_rewards: Array = []
var stats: Dictionary = {}


func to_dictionary() -> Dictionary:
	return {
		"version": version,
		"level": level,
		"xp": xp,
		"starter_id": String(starter_id),
		"owned_characters": owned_characters.duplicate(true),
		"unlocked_worlds": unlocked_worlds.duplicate(true),
		"completed_missions": completed_missions.duplicate(true),
		"inventory": inventory.duplicate(true),
		"resources": resources.duplicate(true),
		"claimed_rewards": claimed_rewards.duplicate(true),
		"stats": stats.duplicate(true)
	}


static func from_dictionary(value: Variant) -> SaveData:
	if typeof(value) != TYPE_DICTIONARY:
		return null
	var required := [
		"version", "level", "xp", "starter_id", "owned_characters",
		"unlocked_worlds", "completed_missions", "inventory",
		"resources", "claimed_rewards", "stats"
	]
	for key in required:
		if not value.has(key):
			return null
	if not _is_integer_number(value.version) or int(value.version) != CURRENT_VERSION:
		return null
	if not _is_integer_number(value.level) or int(value.level) < 1:
		return null
	if not _is_integer_number(value.xp) or int(value.xp) < 0:
		return null
	if typeof(value.starter_id) != TYPE_STRING:
		return null
	for key in ["owned_characters", "unlocked_worlds", "completed_missions", "claimed_rewards"]:
		if typeof(value[key]) != TYPE_ARRAY:
			return null
	for key in ["inventory", "resources", "stats"]:
		if typeof(value[key]) != TYPE_DICTIONARY:
			return null
	for key in ["inventory", "resources"]:
		for item_id in value[key]:
			if typeof(item_id) != TYPE_STRING or not _is_integer_number(value[key][item_id]) or int(value[key][item_id]) < 0:
				return null
	var result := SaveData.new()
	result.version = int(value.version)
	result.level = int(value.level)
	result.xp = int(value.xp)
	result.starter_id = StringName(value.starter_id)
	result.owned_characters = value.owned_characters.duplicate(true)
	result.unlocked_worlds = _normalize_integer_array(value.unlocked_worlds)
	result.completed_missions = value.completed_missions.duplicate(true)
	result.inventory = _normalize_counts(value.inventory)
	result.resources = _normalize_counts(value.resources)
	result.claimed_rewards = value.claimed_rewards.duplicate(true)
	result.stats = value.stats.duplicate(true)
	if not result.unlocked_worlds.has(1):
		return null
	if not result.starter_id.is_empty() and not result.owned_characters.has(String(result.starter_id)):
		return null
	return result


static func _is_integer_number(value: Variant) -> bool:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return false
	return float(value) == floor(float(value))


static func _normalize_counts(source: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key in source:
		result[key] = int(source[key])
	return result


static func _normalize_integer_array(source: Array) -> Array:
	var result: Array = []
	for value in source:
		if not _is_integer_number(value):
			return []
		result.append(int(value))
	return result
