extends Node
## Autoload "Settings": preferências do aparelho (separadas do progresso do jogo)
## e o contador de FPS, que fica visível em qualquer tela.

var path := "user://settings.cfg"
var show_fps := false

var _fps_label: Label


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fps_label = Label.new()
	_fps_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_fps_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_fps_label.offset_right = -48
	_fps_label.offset_top = 16
	_fps_label.add_theme_font_size_override("font_size", 28)
	_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fps_label)
	load_settings()


func _process(_delta: float) -> void:
	if show_fps:
		_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()


func set_show_fps(value: bool) -> void:
	show_fps = value
	_apply()
	var config := ConfigFile.new()
	config.set_value("video", "show_fps", show_fps)
	var error := config.save(path)
	if error != OK:
		push_warning("Não foi possível salvar as configurações: %s" % error_string(error))


func load_settings() -> void:
	var config := ConfigFile.new()
	show_fps = config.load(path) == OK and bool(config.get_value("video", "show_fps", false))
	_apply()


func _apply() -> void:
	_fps_label.visible = show_fps
