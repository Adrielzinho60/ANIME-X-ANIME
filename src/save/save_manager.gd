extends Node
## Autoload SaveManager. Progresso separado das preferências do aparelho.

signal data_changed

const SaveDataType = preload("res://src/save/save_data.gd")
const DEFAULT_PATH := "user://anime_x_anime_save.json"

var path: String = DEFAULT_PATH
var data: SaveData
var _load_blocked := false


func _ready() -> void:
	load_game()


func load_game() -> bool:
	_load_blocked = false
	data = SaveData.new()
	var main_path := _absolute(path)
	var backup_path := _absolute(path + ".bak")
	if not FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".bak"):
		return true
	var primary := _read_valid(path)
	if primary != null:
		data = primary
		return true
	var backup := _read_valid(path + ".bak")
	if backup != null:
		var backup_bytes := FileAccess.get_file_as_bytes(path + ".bak")
		var restore_error := _write_bytes_atomic(main_path, backup_bytes, false)
		if restore_error == OK:
			data = backup
			return true
		data = backup
		push_warning("Save recuperado em memória, mas não foi possível restaurar o arquivo.")
		return true
	_load_blocked = true
	push_error("Save ilegível e sem backup válido. O arquivo foi preservado; gravações bloqueadas.")
	return false


func save_game() -> Error:
	if _load_blocked:
		return ERR_FILE_CORRUPT
	if data == null:
		data = SaveData.new()
	var payload := data.to_dictionary()
	var encoded_payload := JSON.stringify(payload)
	var envelope := {
		"payload": payload,
		"checksum": _checksum(encoded_payload)
	}
	var bytes := JSON.stringify(envelope).to_utf8_buffer()
	return _write_bytes_atomic(_absolute(path), bytes, true)


func draw_starter(ids: Array) -> StringName:
	if data == null:
		data = SaveData.new()
	if not data.starter_id.is_empty():
		return data.starter_id
	if _load_blocked or ids.is_empty():
		return &""
	var candidates: Array[String] = []
	for item in ids:
		var candidate := str(item).strip_edges()
		if not candidate.is_empty() and not candidates.has(candidate):
			candidates.append(candidate)
	if candidates.is_empty():
		return &""
	var previous := data.to_dictionary()
	var chosen := StringName(candidates[randi_range(0, candidates.size() - 1)])
	data.starter_id = chosen
	if not data.owned_characters.has(String(chosen)):
		data.owned_characters.append(String(chosen))
	var error := save_game()
	if error != OK:
		data = SaveDataType.from_dictionary(previous)
		push_error("Não foi possível persistir o personagem inicial: %s" % error_string(error))
		return &""
	data_changed.emit()
	return chosen


func reset_all() -> Error:
	var previous_blocked := _load_blocked
	var old_data := data
	data = SaveData.new()
	_load_blocked = false
	var error := save_game()
	if error != OK:
		data = old_data
		_load_blocked = previous_blocked
		return error
	var backup_abs := _absolute(path + ".bak")
	if FileAccess.file_exists(path + ".bak"):
		var remove_error := DirAccess.remove_absolute(backup_abs)
		if remove_error != OK:
			push_warning("Reset salvo, mas não foi possível remover o backup antigo: %s" % error_string(remove_error))
	data_changed.emit()
	return OK


func _read_valid(file_path: String) -> SaveData:
	if not FileAccess.file_exists(file_path):
		return null
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return null
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("payload") or not parsed.has("checksum"):
		return null
	if typeof(parsed.checksum) != TYPE_STRING or typeof(parsed.payload) != TYPE_DICTIONARY:
		return null
	if _checksum(JSON.stringify(parsed.payload)) != parsed.checksum:
		return null
	return SaveDataType.from_dictionary(parsed.payload)


func _write_bytes_atomic(destination_abs: String, bytes: PackedByteArray, keep_backup: bool) -> Error:
	var directory := destination_abs.get_base_dir()
	var mkdir_error := DirAccess.make_dir_recursive_absolute(directory)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		return mkdir_error
	var temp_abs := destination_abs + ".tmp"
	var temp_file := FileAccess.open(temp_abs, FileAccess.WRITE)
	if temp_file == null:
		return FileAccess.get_open_error()
	temp_file.store_buffer(bytes)
	temp_file.flush()
	var write_error := temp_file.get_error()
	temp_file.close()
	if write_error != OK:
		return write_error
	var temp_as_text := FileAccess.get_file_as_string(temp_abs)
	if temp_as_text.is_empty() and bytes.size() > 0:
		return ERR_FILE_CORRUPT
	var parsed: Variant = JSON.parse_string(temp_as_text)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("payload") or not parsed.has("checksum"):
		return ERR_FILE_CORRUPT
	if typeof(parsed.payload) != TYPE_DICTIONARY or _checksum(JSON.stringify(parsed.payload)) != str(parsed.checksum):
		return ERR_FILE_CORRUPT
	if SaveDataType.from_dictionary(parsed.payload) == null:
		return ERR_FILE_CORRUPT

	var backup_abs := destination_abs + ".bak"
	var had_destination := FileAccess.file_exists(destination_abs)
	if FileAccess.file_exists(backup_abs):
		var remove_backup_error := DirAccess.remove_absolute(backup_abs)
		if remove_backup_error != OK:
			return remove_backup_error
	if had_destination:
		var move_old_error := DirAccess.rename_absolute(destination_abs, backup_abs)
		if move_old_error != OK:
			return move_old_error
	var move_new_error := DirAccess.rename_absolute(temp_abs, destination_abs)
	if move_new_error != OK:
		if had_destination and FileAccess.file_exists(backup_abs):
			DirAccess.rename_absolute(backup_abs, destination_abs)
		return move_new_error
	if not keep_backup and FileAccess.file_exists(backup_abs):
		var cleanup_error := DirAccess.remove_absolute(backup_abs)
		if cleanup_error != OK:
			push_warning("Não foi possível remover backup: %s" % error_string(cleanup_error))
	return OK


func _checksum(value: String) -> String:
	var context := HashingContext.new()
	var error := context.start(HashingContext.HASH_SHA256)
	if error != OK:
		return ""
	context.update(value.to_utf8_buffer())
	return context.finish().hex_encode()


func _absolute(value: String) -> String:
	if value.begins_with("user://"):
		return ProjectSettings.globalize_path(value)
	if value.begins_with("res://"):
		return ProjectSettings.globalize_path(value)
	return value
