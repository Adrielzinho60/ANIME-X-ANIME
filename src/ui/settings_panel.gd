extends Control
## Tela de configurações. Novas opções entram apenas quando funcionarem.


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

	var back := Button.new()
	back.text = "Voltar"
	back.custom_minimum_size = Vector2(520, 88)
	back.add_theme_font_size_override("font_size", 30)
	back.pressed.connect(queue_free)
	box.add_child(back)
