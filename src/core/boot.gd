extends Node3D
const SettingsPanel := preload("res://src/ui/settings_panel.gd")
## Tela de diagnóstico da etapa 0: confirma que o 3D renderiza no aparelho
## e mostra em qual arquitetura o APK está rodando. Será substituída pelo menu.

var _mesh: MeshInstance3D
var _info: Label


func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("1c2140")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("8a90c0")
	add_child(env)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 0, 4)
	add_child(camera)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, 30, 0)
	add_child(light)

	_mesh = MeshInstance3D.new()
	_mesh.mesh = TorusMesh.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("ff8fb1")
	_mesh.material_override = material
	add_child(_mesh)

	var layer := CanvasLayer.new()
	add_child(layer)
	_info = Label.new()
	_info.position = Vector2(48, 32)
	_info.add_theme_font_size_override("font_size", 28)
	layer.add_child(_info)

	var settings := Button.new()
	settings.text = "Configurações"
	settings.custom_minimum_size = Vector2(320, 88)
	settings.add_theme_font_size_override("font_size", 30)
	settings.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	settings.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	settings.grow_vertical = Control.GROW_DIRECTION_BEGIN
	settings.offset_right = -48
	settings.offset_bottom = -32
	settings.pressed.connect(func() -> void: layer.add_child(SettingsPanel.new()))
	layer.add_child(settings)


func _process(delta: float) -> void:
	_mesh.rotate_x(delta * 0.7)
	_mesh.rotate_y(delta)
	_info.text = "ANIME X ANIME  v%s\nProcesso: %s\nAparelho: %s\nGPU: %s" % [
		ProjectSettings.get_setting("application/config/version"),
		architecture_name(),
		OS.get_model_name(),
		RenderingServer.get_video_adapter_name(),
	]


## Arquitetura do binário em execução (não a do processador).
static func architecture_name() -> String:
	if OS.has_feature("arm64"):
		return "ARM 64 bits (arm64-v8a)"
	if OS.has_feature("arm32"):
		return "ARM 32 bits (armeabi-v7a)"
	return "PC (%s)" % Engine.get_architecture_name()
