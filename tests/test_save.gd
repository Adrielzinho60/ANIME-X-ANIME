extends SceneTree
## Testes isolados: godot --headless --path . -s tests/test_save.gd

const ManagerScript = preload("res://src/save/save_manager.gd")
var failures := 0
var manager: Variant
var test_path := "user://save_manager_test.json"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_cleanup()
	manager = ManagerScript.new()
	manager.path = test_path
	manager.load_game()

	# Ida e volta.
	manager.data.level = 7
	manager.data.xp = 125
	manager.data.inventory = {"pocao": 3}
	var first_save_error: Error = manager.save_game()
	_check(first_save_error == OK, "gravação inicial: " + error_string(first_save_error))
	var second: Variant = ManagerScript.new()
	second.path = test_path
	_check(second.load_game(), "leitura do save")
	_check(second.data.level == 7 and second.data.xp == 125, "round-trip de nível e XP")
	_check(second.data.inventory.get("pocao", 0) == 3, "round-trip do inventário")

	# Backup: segunda gravação mantém a versão anterior recuperável.
	manager.data.level = 8
	var second_save_error: Error = manager.save_game()
	_check(second_save_error == OK, "segunda gravação cria backup: " + error_string(second_save_error))
	_write_text(test_path, "{arquivo quebrado")
	_check(second.load_game(), "recuperação do backup")
	_check(second.data.level == 7, "backup recupera versão anterior")

	# Arquivo temporário abandonado não substitui o save válido.
	_write_text(test_path + ".tmp", "interrupção")
	_check(second.load_game() and second.data.level == 7, "temporário abandonado é ignorado")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path + ".tmp"))

	# Sorteio ocorre uma vez e persiste.
	var starter: StringName = second.draw_starter(["heroi_a", "heroi_b", "heroi_c"])
	_check(not starter.is_empty(), "primeiro personagem é sorteado")
	var repeated: StringName = second.draw_starter(["outro_a", "outro_b"])
	_check(repeated == starter, "personagem inicial não muda")
	var third: Variant = ManagerScript.new()
	third.path = test_path
	_check(third.load_game() and third.data.starter_id == starter, "personagem inicial persiste")

	# Reset não pode permitir que o backup antigo restaure progresso.
	_check(third.reset_all() == OK, "reset completo")
	_check(third.data.level == 1 and third.data.starter_id.is_empty(), "reset retorna ao estado inicial")
	_check(not FileAccess.file_exists(test_path + ".bak"), "reset remove backup antigo")
	_write_text(test_path, "corrupção após reset")
	var after_reset: Variant = ManagerScript.new()
	after_reset.path = test_path
	_check(not after_reset.load_game(), "backup antigo não ressuscita progresso")
	var corrupt_before: PackedByteArray = FileAccess.get_file_as_bytes(test_path)
	_check(after_reset.save_game() != OK, "save corrompido bloqueia gravação")
	_check(FileAccess.get_file_as_bytes(test_path) == corrupt_before, "save ilegível não é sobrescrito")

	_cleanup()
	after_reset.free()
	third.free()
	second.free()
	manager.free()
	print("SAVE TESTS OK" if failures == 0 else "SAVE TESTS FALHARAM")
	quit(1 if failures > 0 else 0)


func _write_text(relative_path: String, value: String) -> void:
	var file := FileAccess.open(relative_path, FileAccess.WRITE)
	if file != null:
		file.store_string(value)
		file.close()


func _cleanup() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		var absolute := ProjectSettings.globalize_path(test_path + suffix)
		if FileAccess.file_exists(test_path + suffix):
			DirAccess.remove_absolute(absolute)


func _check(condition: bool, description: String) -> void:
	print(("ok: " if condition else "FALHOU: ") + description)
	if not condition:
		failures += 1
