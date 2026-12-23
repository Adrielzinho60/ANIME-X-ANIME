extends Control
## Tela de configurações. Novas opções entram apenas quando funcionarem.

var _reset_notice: AcceptDialog
var _reset_confirmation: ConfirmationDialog
var _reset_result: AcceptDialog


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color(0.07, 0.08, 0.16, 0.96)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 32)
	center.add_child(box)

	var title := Label.new()
	title.text = "Configurações"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	box.add_child(title)

	var fps := CheckButton.new()
	fps.name = "FpsToggle"
	fps.text = "Mostrar contador de FPS"
	fps.button_pressed = Settings.show_fps
	fps.custom_minimum_size = Vector2(520, 88)
	fps.add_theme_font_size_override("font_size", 30)
	fps.toggled.connect(Settings.set_show_fps)
	box.add_child(fps)

	var reset := Button.new()
	reset.name = "ResetProgressButton"
	reset.text = "Redefinir todo o progresso"
	reset.custom_minimum_size = Vector2(520, 88)
	reset.add_theme_font_size_override("font_size", 30)
	reset.pressed.connect(_on_reset_pressed)
	box.add_child(reset)

	_reset_notice = AcceptDialog.new()
	_reset_notice.name = "ResetNoticeDialog"
	_reset_notice.title = "Atenção"
	_reset_notice.dialog_text = "Esta ação apagará todo o progresso salvo, incluindo personagens, mundos, missões e inventário. Deseja continuar?"
	_reset_notice.get_ok_button().text = "Continuar"
	_reset_notice.confirmed.connect(_on_reset_notice_confirmed)
	add_child(_reset_notice)

	_reset_confirmation = ConfirmationDialog.new()
	_reset_confirmation.name = "ResetConfirmationDialog"
	_reset_confirmation.title = "Confirmação final"
	_reset_confirmation.dialog_text = "Tem certeza? Todo o progresso será apagado e não poderá ser recuperado."
	_reset_confirmation.get_ok_button().text = "Sim, apagar tudo"
	_reset_confirmation.get_cancel_button().text = "Cancelar"
	_reset_confirmation.confirmed.connect(_on_reset_confirmed)
	add_child(_reset_confirmation)

	_reset_result = AcceptDialog.new()
	_reset_result.name = "ResetResultDialog"
	_reset_result.title = "Redefinição"
	add_child(_reset_result)

	var back := Button.new()
	back.text = "Voltar"
	back.custom_minimum_size = Vector2(520, 88)
	back.add_theme_font_size_override("font_size", 30)
	back.pressed.connect(queue_free)
	box.add_child(back)


func _on_reset_pressed() -> void:
	_show_dialog(_reset_notice)


func _on_reset_notice_confirmed() -> void:
	_show_dialog(_reset_confirmation)


func _on_reset_confirmed() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager == null:
		_reset_result.dialog_text = "O sistema de salvamento não está disponível."
		_show_dialog(_reset_result)
		return
	var reset_error: Error = save_manager.reset_all()
	if reset_error == OK:
		_reset_result.dialog_text = "Todo o progresso foi redefinido. Um novo personagem inicial será sorteado quando uma nova partida começar."
	else:
		_reset_result.dialog_text = "Não foi possível redefinir o progresso. O save anterior foi preservado. Erro: %s" % error_string(reset_error)
	_reset_result.popup_centered()


func _show_dialog(dialog: Window) -> void:
	if DisplayServer.get_name() != "headless":
		dialog.popup_centered()
