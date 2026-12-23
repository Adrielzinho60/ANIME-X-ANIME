extends SceneTree
## Uso: godot --headless --path . -s tests/run_tests.gd

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var settings: Node = root.get_node("Settings")
	settings.path = "user://settings_test.cfg"
	DirAccess.remove_absolute(settings.path)
	settings.load_settings()
	_check(not settings.show_fps, "FPS desligado por padrão")

	var boot: Node = load("res://scenes/boot/boot.tscn").instantiate()
	root.add_child(boot)
	await process_frame

	var panel: Control = load("res://src/ui/settings_panel.gd").new()
	root.add_child(panel)
	await process_frame
	var toggle: CheckButton = panel.find_child("FpsToggle", true, false)
	toggle.button_pressed = true
	_check(settings.show_fps, "o botão liga o FPS")
	settings.show_fps = false
	settings.load_settings()
	_check(settings.show_fps, "a opção continua salva")

	DirAccess.remove_absolute(settings.path)
	print("TESTES OK" if _failures == 0 else "TESTES FALHARAM")
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, what: String) -> void:
	print(("ok: " if ok else "FALHOU: ") + what)
	if not ok:
		_failures += 1
