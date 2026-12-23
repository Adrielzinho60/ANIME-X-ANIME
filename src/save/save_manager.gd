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
	if not FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".bak"):
		return true
	var primary := _read_valid(path)
	if primary != null:
		data = primary
		return true
	var backup := _read_valid(path + ".bak")
	if backup != null:
		var backup_bytes := FileAccess.get_file_as_bytes(path + ".bak")
		var restore_error := _write_bytes_atomic(_absolute(path), backup_bytes, false)
		if restore_error == OK:
			data = backup
			return true
		data = backup
		push_warning("Save recuperado em memória, mas não foi possível restaurar o arquivo.")
		return true
	_load_blocked = true
	push_warning("Save ilegível e sem backup válido. O arquivo foi preservado; gravações bloqueadas.")
	return false


func save_game() -> Error:
	if _load_blocked:
		return ERR_FILE_CORRUPT
	if data == null:
		data = SaveData.new()
	var payload_json := JSON.stringify(data.to_dictionary())
	var envelope := {
		"payload_json": payload_json,
		"checksum": _checksum(payload_json)
	}
	return _write_bytes_atomic(_absolute(path), JSON.stringify(envelope).to_utf8_buffer(), true)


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
	var error := _write_bytes_atomic(
		_absolute(path),
		JSON.stringify({
			"payload_json": JSON.stringify(data.to_dictionary()),
			"checksum": _checksum(JSON.stringify(data.to_dictionary()))
		}).to_utf8_buffer(),
		false
	)
	if error != OK:
		data = old_data
		_load_blocked = previous_blocked
		return error
	data_changed.emit()
	return OK


func _read_valid(file_path: String) -> SaveData:
	if not FileAccess.file_exists(file_path):
		return null
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return null
	var envelope_text := file.get_as_text()
	file.close()
	var envelope: Variant = _parse_json(envelope_text)
	if typeof(envelope) != TYPE_DICTIONARY:
		return null
	if typeof(envelope.get("payload_json")) != TYPE_STRING:
		return null
	if typeof(envelope.get("checksum")) != TYPE_STRING:
		return null
	var payload_json: String = envelope.payload_json
	if _checksum(payload_json) != envelope.checksum:
		return null
	var payload: Variant = _parse_json(payload_json)
	return SaveDataType.from_dictionary(payload)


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
	temp_file.close()
	var check_bytes := FileAccess.get_file_as_bytes(temp_abs)
	if check_bytes != bytes:
		push_error("Save temp readback mismatch: expected %d bytes, got %d" % [bytes.size(), check_bytes.size()])
		return ERR_FILE_CORRUPT
	var temp_text := check_bytes.get_string_from_utf8()
	var envelope: Variant = _parse_json(temp_text)
	if typeof(envelope) != TYPE_DICTIONARY:
		push_error("Save temp envelope JSON invalid: " + temp_text)
		return ERR_FILE_CORRUPT
	if typeof(envelope.get("payload_json")) != TYPE_STRING or typeof(envelope.get("checksum")) != TYPE_STRING:
		push_error("Save temp envelope fields invalid")
		return ERR_FILE_CORRUPT
	var payload_json: String = envelope.payload_json
	if _checksum(payload_json) != envelope.checksum:
		push_error("Save temp checksum mismatch")
		return ERR_FILE_CORRUPT
	if SaveDataType.from_dictionary(JSON.parse_string(payload_json)) == null:
		push_error("Save temp payload schema invalid: " + payload_json)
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
			if FileAccess.file_exists(destination_abs):
				DirAccess.remove_absolute(destination_abs)
			if FileAccess.file_exists(backup_abs):
				DirAccess.rename_absolute(backup_abs, destination_abs)
			return cleanup_error
	return OK


func _checksum(value: String) -> String:
	var context := HashingContext.new()
	var error := context.start(HashingContext.HASH_SHA256)
	if error != OK:
		return ""
	context.update(value.to_utf8_buffer())
	return context.finish().hex_encode()


func _absolute(value: String) -> String:
	if value.begins_with("user://") or value.begins_with("res://"):
		return ProjectSettings.globalize_path(value)
	return value


func _parse_json(value: String) -> Variant:
	var parser := JSON.new()
	if parser.parse(value) != OK:
		return null
	return parser.data
