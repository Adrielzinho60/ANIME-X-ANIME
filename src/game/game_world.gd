extends Node3D
## Primeira área jogável procedural: ilha central, personagens, portais e controles mobile.
const CHARACTER_IDS := ["kael", "yuna", "riku", "sora", "akari"]
const CHARACTERS := {
	"kael": {"name":"Kael", "class":"Espadachim", "rarity":"Comum", "color":Color("#65b7ff"), "hp":110, "power":18, "skill":"Corte Celeste"},
	"yuna": {"name":"Yuna", "class":"Arcanista", "rarity":"Normal", "color":Color("#c28aff"), "hp":85, "power":27, "skill":"Orbe Astral"},
	"riku": {"name":"Riku", "class":"Guardião", "rarity":"Bom", "color":Color("#55d6a3"), "hp":155, "power":14, "skill":"Muralha Viva"},
	"sora": {"name":"Sora", "class":"Atirador", "rarity":"Profissional", "color":Color("#ffbd62"), "hp":95, "power":23, "skill":"Rajada Solar"},
	"akari": {"name":"Akari", "class":"Invocadora", "rarity":"Mítico", "color":Color("#ff789b"), "hp":100, "power":30, "skill":"Fênix Etérea"}
}
const WORLD_NAMES := ["Ilha do Despertar", "Floresta dos Ecos", "Reino das Cinzas"]
var player: CharacterBody3D
var camera: Camera3D
var hud: CanvasLayer
var status_label: Label
var destination_panel: PanelContainer
var current_world := 1
var boss_active := false
var boss_health := 100
var attack_cooldown := 0.0
var selected_id := ""
var _move_vector := Vector2.ZERO
var _intro: PanelContainer

func _ready() -> void:
	randomize()
	for action in ["move_left", "move_right", "move_forward", "move_back"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_build_environment()
	_build_island()
	_create_player()
	_build_portals()
	_build_hud()
	_show_first_draw()

func _process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if player != null and camera != null:
		var target := player.global_position + Vector3(0, 2.0, 0)
		camera.global_position = camera.global_position.lerp(target + Vector3(0, 8, 10), minf(delta * 4.0, 1.0))
		camera.look_at(target)
	_update_status()

func _physics_process(_delta: float) -> void:
	if player == null:
		return
	var axis := Vector2.ZERO
	axis.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	axis.y = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	axis += _move_vector
	if axis.length() > 1.0:
		axis = axis.normalized()
	player.velocity.x = axis.x * 6.0
	player.velocity.z = axis.y * 6.0
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * get_physics_process_delta_time()
	else:
		player.velocity.y = -0.5
	player.move_and_slide()
	var bounds := Vector2(player.position.x, player.position.z)
	if bounds.length() > 29.0:
		var clamped := bounds.normalized() * 29.0
		player.position.x = clamped.x
		player.position.z = clamped.y
	if axis.length() > 0.05:
		player.rotation.y = lerp_angle(player.rotation.y, atan2(axis.x, axis.y), 0.2)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#315b91")
	sky_mat.sky_horizon_color = Color("#e2bda4")
	sky_mat.ground_bottom_color = Color("#182c46")
	sky_mat.ground_horizon_color = Color("#b4a58e")
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#a9c8ff")
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)
	camera = Camera3D.new()
	camera.position = Vector3(0, 9, 12)
	camera.fov = 62.0
	add_child(camera)
	camera.current = true

func _build_island() -> void:
	var water := MeshInstance3D.new()
	var water_mesh := CylinderMesh.new()
	water_mesh.top_radius = 70.0
	water_mesh.bottom_radius = 70.0
	water_mesh.height = 1.0
	water.mesh = water_mesh
	water.position.y = -3.0
	water.material_override = _material(Color("#286f9b"), 0.18, 0.25)
	add_child(water)
	var island_body := StaticBody3D.new()
	island_body.name = "WorldGround"
	island_body.position.y = -1.0
	var island_mesh := CylinderMesh.new()
	island_mesh.top_radius = 32.0
	island_mesh.bottom_radius = 29.0
	island_mesh.height = 2.0
	var land := MeshInstance3D.new()
	land.name = "Land"
	land.mesh = island_mesh
	land.material_override = _material(Color("#75a978"))
	island_body.add_child(land)
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 31.0
	shape.height = 2.0
	collider.shape = shape
	island_body.add_child(collider)
	add_child(island_body)
	_add_box(Vector3(0, 0.04, 0), Vector3(12, 0.12, 12), Color("#d7c59a"))
	_add_tree(Vector3(-13, 0, -9))
	_add_tree(Vector3(14, 0, -11))
	_add_tree(Vector3(-16, 0, 10))
	_add_tree(Vector3(17, 0, 11))
	_add_tree(Vector3(0, 0, -20))
	_add_tree(Vector3(0, 0, 21))
	_add_crystal(Vector3(-7, 0, 4), Color("#70d9ee"))
	_add_crystal(Vector3(8, 0, -4), Color("#d9a0ff"))
	_add_crystal(Vector3(0, 0, 9), Color("#ffd77a"))

func _create_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.1, 4)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)
	var model := Node3D.new()
	model.name = "AnimeCharacter"
	player.add_child(model)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.38
	body_mesh.height = 1.05
	body.mesh = body_mesh
	body.position.y = 0.88
	body.material_override = _material(Color("#5c83c8"))
	model.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.29
	head_mesh.height = 0.58
	head.mesh = head_mesh
	head.position.y = 1.62
	head.material_override = _material(Color("#f2c5a5"))
	model.add_child(head)
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.31
	hair_mesh.height = 0.35
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 1.84, -0.04)
	hair.material_override = _material(Color("#26334d"))
	model.add_child(hair)
	var aura := MeshInstance3D.new()
	var aura_mesh := TorusMesh.new()
	aura_mesh.inner_radius = 0.42
	aura_mesh.outer_radius = 0.47
	aura.mesh = aura_mesh
	aura.position.y = 0.08
	aura.rotation.x = PI / 2.0
	aura.material_override = _material(Color("#8bdcff"), 0.4, 0.25)
	model.add_child(aura)
	add_child(player)

func _build_portals() -> void:
	_create_portal(Vector3(-10, 0, -1), "Mundo 1", Color("#64d8ff"), "world_1")
	_create_portal(Vector3(0, 0, -12), "Mundo 2", Color("#a58aff"), "world_2")
	_create_portal(Vector3(10, 0, -1), "Mundo 3", Color("#ff936c"), "world_3")
	_create_portal(Vector3(-13, 0, 7), "Chefe: Guardião", Color("#f5d36b"), "boss_1")
	_create_portal(Vector3(13, 0, 7), "Chefe: Espectro", Color("#e78cff"), "boss_2")

func _create_portal(pos: Vector3, title: String, color: Color, portal_id: String) -> void:
	var root := Node3D.new()
	root.position = pos
	root.name = portal_id
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.85
	torus.outer_radius = 1.05
	ring.mesh = torus
	ring.rotation.x = PI / 2.0
	ring.position.y = 1.55
	ring.material_override = _material(color, 0.35, 0.15)
	root.add_child(ring)
	var pillar_mat := _material(color.darkened(0.3))
	for side in [-1.0, 1.0]:
		var pillar := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.16
		mesh.bottom_radius = 0.23
		mesh.height = 3.2
		pillar.mesh = mesh
		pillar.position = Vector3(side * 0.95, 1.55, 0)
		pillar.material_override = pillar_mat
		root.add_child(pillar)
	add_child(root)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var top := PanelContainer.new()
	top.position = Vector2(18, 16)
	top.custom_minimum_size = Vector2(370, 92)
	hud.add_child(top)
	var top_col := VBoxContainer.new()
	top.add_child(top_col)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 17)
	top_col.add_child(status_label)
	var portal_button := _make_button("Portais e destinos", Vector2(220, 54))
	portal_button.position = Vector2(18, 120)
	portal_button.pressed.connect(_open_destinations)
	hud.add_child(portal_button)
	var attack := _make_button("ATACAR", Vector2(116, 70))
	attack.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	attack.position = Vector2(-145, -105)
	attack.pressed.connect(_attack)
	hud.add_child(attack)
	var skill := _make_button("HABILIDADE", Vector2(145, 60))
	skill.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	skill.position = Vector2(-305, -95)
	skill.pressed.connect(_use_skill)
	hud.add_child(skill)
	var directions := [
		["▲", Vector2(100, -190), "move_forward"],
		["▼", Vector2(100, -75), "move_back"],
		["◀", Vector2(40, -132), "move_left"],
		["▶", Vector2(160, -132), "move_right"]
	]
	for item in directions:
		var b := _make_button(item[0], Vector2(54, 54))
		b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		b.position = item[1]
		var action: String = item[2]
		b.button_down.connect(func(): Input.action_press(action))
		b.button_up.connect(func(): Input.action_release(action))
		hud.add_child(b)
	var menu := _make_button("Personagens", Vector2(180, 52))
	menu.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	menu.position = Vector2(-198, 18)
	menu.pressed.connect(_show_roster)
	hud.add_child(menu)

func _show_first_draw() -> void:
	var id := str(SaveManager.data.starter_id)
	if id.is_empty():
		id = str(SaveManager.draw_starter(CHARACTER_IDS))
	if id.is_empty():
		id = CHARACTER_IDS[0]
	selected_id = id
	_apply_character(id)
	_intro = _make_panel(Vector2(430, 270))
	_intro.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_intro.position = Vector2(-215, -135)
	var col := VBoxContainer.new()
	_intro.add_child(col)
	var title := Label.new()
	title.text = "SEU PRIMEIRO PERSONAGEM"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	col.add_child(title)
	col.add_child(_character_description(id))
	var ok := _make_button("Começar aventura", Vector2(0, 54))
	ok.pressed.connect(func(): _intro.queue_free())
	col.add_child(ok)
	hud.add_child(_intro)

func _apply_character(id: String) -> void:
	selected_id = id
	var info: Dictionary = CHARACTERS.get(id, CHARACTERS[CHARACTER_IDS[0]])
	if player == null:
		return
	var model := player.get_node_or_null("AnimeCharacter")
	if model == null:
		return
	var body := model.get_child(0) as MeshInstance3D
	body.material_override = _material(info.color)
	var aura := model.get_child(3) as MeshInstance3D
	aura.material_override = _material(info.color, 0.4, 0.25)
	SaveManager.data.stats["active_character"] = id
	SaveManager.save_game()

func _show_roster() -> void:
	var panel := _make_panel(Vector2(500, 440))
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-250, -220)
	var col := VBoxContainer.new()
	panel.add_child(col)
	var heading := Label.new()
	heading.text = "PERSONAGENS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 24)
	col.add_child(heading)
	for id in CHARACTER_IDS:
		var row := HBoxContainer.new()
		var info: Dictionary = CHARACTERS[id]
		var b := _make_button("%s — %s (%s)" % [info.name, info["class"], info.rarity], Vector2(0, 52))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = not SaveManager.data.owned_characters.has(id)
		b.pressed.connect(func(): _apply_character(id); panel.queue_free())
		row.add_child(b)
		col.add_child(row)
	var close := _make_button("Fechar", Vector2(0, 48))
	close.pressed.connect(func(): panel.queue_free())
	col.add_child(close)
	hud.add_child(panel)

func _open_destinations() -> void:
	if is_instance_valid(destination_panel):
		destination_panel.queue_free()
	destination_panel = _make_panel(Vector2(500, 480))
	destination_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	destination_panel.position = Vector2(-250, -240)
	var col := VBoxContainer.new()
	destination_panel.add_child(col)
	var heading := Label.new()
	heading.text = "PORTAIS DIMENSIONAIS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 22)
	col.add_child(heading)
	for i in range(3):
		var index := i + 1
		var unlocked := SaveManager.data.unlocked_worlds.has(index)
		var label_text: String = str(WORLD_NAMES[i]) + (" — VIAJAR" if unlocked else " — BLOQUEADO (nível %d + missão especial)" % (index * 10))
		var b := _make_button(label_text, Vector2(0, 54))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = not unlocked
		b.pressed.connect(func(): _travel_to_world(index))
		col.add_child(b)
	var bosses := _make_button("Portal extra: Chefe Guardião", Vector2(0, 50))
	bosses.pressed.connect(func(): _start_boss("Guardião Dimensional"))
	col.add_child(bosses)
	var boss2 := _make_button("Portal extra: Chefe Espectro", Vector2(0, 50))
	boss2.pressed.connect(func(): _start_boss("Espectro Astral"))
	col.add_child(boss2)
	var close := _make_button("Fechar", Vector2(0, 45))
	close.pressed.connect(func(): destination_panel.queue_free())
	col.add_child(close)
	hud.add_child(destination_panel)

func _travel_to_world(index: int) -> void:
	if not SaveManager.data.unlocked_worlds.has(index):
		return
	current_world = index
	boss_active = false
	player.position = Vector3(0, 1.1, 4)
	var colors := [Color("#75a978"), Color("#4d9c83"), Color("#a66b59")]
	var ground := get_node_or_null("WorldGround/Land")
	if ground is MeshInstance3D:
		ground.material_override = _material(colors[index - 1])
	if is_instance_valid(destination_panel):
		destination_panel.queue_free()
	status_label.text = "Explorando: " + WORLD_NAMES[index - 1]

func _start_boss(boss_name: String) -> void:
	boss_active = true
	boss_health = 100
	if is_instance_valid(destination_panel):
		destination_panel.queue_free()
	var boss := get_node_or_null("Boss")
	if boss != null:
		boss.queue_free()
	var enemy := MeshInstance3D.new()
	enemy.name = "Boss"
	var mesh := SphereMesh.new()
	mesh.radius = 1.25
	mesh.height = 2.5
	enemy.mesh = mesh
	enemy.position = Vector3(0, 1.5, -5)
	enemy.material_override = _material(Color("#a63f73"), 0.25, 0.1)
	add_child(enemy)
	status_label.text = "CHEFE: %s | HP 100" % boss_name

func _attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.45
	if boss_active:
		boss_health = maxi(0, boss_health - int(CHARACTERS[selected_id].power))
		status_label.text = "Chefe atingido! HP: %d" % boss_health
		if boss_health == 0:
			_defeat_boss()
	else:
		status_label.text = "Ataque executado — aproxime-se de um portal para viajar."

func _use_skill() -> void:
	var info: Dictionary = CHARACTERS[selected_id]
	status_label.text = "%s: %s ativada!" % [info.name, info.skill]
	if boss_active:
		boss_health = maxi(0, boss_health - int(info.power * 2))
		if boss_health == 0:
			_defeat_boss()

func _defeat_boss() -> void:
	boss_active = false
	var boss := get_node_or_null("Boss")
	if boss != null:
		boss.queue_free()
	SaveManager.data.resources["cristal_dimensional"] = int(SaveManager.data.resources.get("cristal_dimensional", 0)) + 1
	SaveManager.save_game()
	status_label.text = "Chefe derrotado! Cristal dimensional obtido."

func _update_status() -> void:
	if status_label == null:
		return
	if boss_active:
		status_label.text = "Chefe dimensional | HP %d | %s" % [boss_health, CHARACTERS[selected_id].name]
	else:
		status_label.text = "%s  •  Nv. %d  •  %s\n%s" % [CHARACTERS[selected_id].name, SaveManager.data.level, CHARACTERS[selected_id]["class"], WORLD_NAMES[current_world - 1]]

func _character_description(id: String) -> Control:
	var info: Dictionary = CHARACTERS[id]
	var label := Label.new()
	label.text = "%s\nClasse: %s\nRaridade: %s\nHP: %d  •  Poder: %d\nHabilidade: %s" % [info.name, info["class"], info.rarity, info.hp, info.power, info.skill]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 19)
	return label

func _make_button(caption: String, minimum: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = minimum
	button.add_theme_font_size_override("font_size", 17)
	return button

func _make_panel(minimum: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = minimum
	panel.add_theme_stylebox_override("panel", _panel_style())
	return panel

func _panel_style() -> StyleBox:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#17243aee")
	style.border_color = Color("#8bbbe8")
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style

func _material(color: Color, metallic: float = 0.0, roughness: float = 0.55) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material

func _add_box(pos: Vector3, size: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = pos
	mesh.material_override = _material(color)
	add_child(mesh)

func _add_tree(pos: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.28
	trunk_mesh.height = 1.8
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 0.9, 0)
	trunk.material_override = _material(Color("#76533e"))
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.15
	crown_mesh.height = 2.0
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0, 2.25, 0)
	crown.material_override = _material(Color("#3e936d"))
	add_child(crown)

func _add_crystal(pos: Vector3, color: Color) -> void:
	var crystal := MeshInstance3D.new()
	var mesh := PrismMesh.new()
	mesh.size = Vector3(0.8, 1.8, 0.8)
	crystal.mesh = mesh
	crystal.position = pos + Vector3(0, 0.9, 0)
	crystal.rotation_degrees = Vector3(0, 20, 8)
	crystal.material_override = _material(color, 0.45, 0.18)
	add_child(crystal)
