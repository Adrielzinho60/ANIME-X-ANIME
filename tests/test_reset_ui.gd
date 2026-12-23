extends SceneTree
## Testa o fluxo de confirmação sem tocar no save real do jogador.

const PanelScript = preload("res://src/ui/settings_panel.gd")
const TEST_PATH := "user://settings_reset_ui_test.json"
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	SaveManager.path = TEST_PATH
	SaveManager.data = SaveData.new()
	SaveManager.data.level = 42
	SaveManager.data.xp = 900
	_check(SaveManager.save_game() == OK, "prepara save isolado")

	var panel := PanelScript.new()
	root.add_child(panel)
	var reset_button := panel.find_child("ResetProgressButton", true, false) as Button
	var notice := panel.find_child("ResetNoticeDialog", true, false) as AcceptDialog
	var confirmation := panel.find_child("ResetConfirmationDialog", true, false) as ConfirmationDialog
	_check(reset_button != null, "botão de reset existe")
	_check(notice != null and confirmation != null, "duas confirmações existem")

	if reset_button != null and notice != null and confirmation != null:
		reset_button.pressed.emit()
		_check(SaveManager.data.level == 42, "abrir aviso não apaga progresso")
		notice.confirmed.emit()
		_check(SaveManager.data.level == 42, "primeira confirmação não apaga progresso")
		confirmation.confirmed.emit()
		_check(SaveManager.data.level == 1 and SaveManager.data.xp == 0, "segunda confirmação executa reset")

	panel.free()
	for suffix in ["", ".bak", ".tmp"]:
		var file_path: String = TEST_PATH + str(suffix)
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
	print("RESET UI TESTS OK" if failures == 0 else "RESET UI TESTS FALHARAM")
	quit(1 if failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	print(("ok: " if condition else "FALHOU: ") + description)
	if not condition:
		failures += 1
