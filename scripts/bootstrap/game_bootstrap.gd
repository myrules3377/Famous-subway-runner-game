extends Node3D
## Run coordinator and touch-friendly HUD.

@onready var runner: CharacterBody3D = $Runner
@onready var camera: Camera3D = $Camera3D
@onready var director: Node3D = $GameplayDirector
@onready var world_builder: Node3D = $WorldBuilder

var _hud: CanvasLayer
var _status_label: Label
var _start_button: Button
var _character_button: Button
var _character_panel: PanelContainer
var _character_status: Label
var _character_grid: GridContainer
var _character_preview_visual: Node3D
var _pause_button: Button
var _game_over_panel: PanelContainer
var _distance_label: Label
var _graphics_buttons: Array[Button] = []
var _top_nav_buttons: Array[Button] = []
var _bottom_nav_buttons: Array[Button] = []
var _info_panel: PanelContainer
var _season_button: Button
var _event_button: Button
var _wallet_button: Button
var _token_button: Button
var _progress_button: Button
var _camera_fov_target: float = 68.0

func _ready() -> void:
	_configure_input_actions()
	runner.obstacle_hit.connect(_on_obstacle_hit)
	EventBus.player_hit.connect(_on_player_hit)
	director.stats_updated.connect(_on_stats_updated)
	CharacterCatalog.character_selected.connect(_on_character_selected)
	if GameStateMachine.current_state != GameStateMachine.State.MENU:
		GameStateMachine.transition_to(GameStateMachine.State.MENU)
	_build_hud()
	_update_graphics_buttons()
	_update_hud()

func _process(_delta: float) -> void:
	var running := GameStateMachine.is_running()
	var speed_value := float(director.get("current_speed"))
	var camera_height := 4.5 if not running else 4.85 + clampf((speed_value - 12.0) * 0.035, 0.0, 0.38)
	var camera_distance := 8.0 if not running else 8.7
	var target := runner.global_position + Vector3(0.0, camera_height, camera_distance)
	camera.global_position = camera.global_position.lerp(target, 0.065)
	_camera_fov_target = 68.0 if not running else 69.0 + clampf((speed_value - 12.0) * 0.62, 0.0, 6.2)
	camera.fov = lerpf(camera.fov, _camera_fov_target, 0.045)
	camera.look_at(runner.global_position + Vector3(0.0, 1.0, -7.0), Vector3.UP)
	if Input.is_action_just_pressed("pause"):
		toggle_pause()

func _configure_input_actions() -> void:
	_add_key("move_left", KEY_A)
	_add_key("move_left", KEY_LEFT)
	_add_key("move_right", KEY_D)
	_add_key("move_right", KEY_RIGHT)
	_add_key("jump", KEY_SPACE)
	_add_key("slide", KEY_S)
	_add_key("pause", KEY_ESCAPE)

func _add_key(action_name: StringName, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _build_hud() -> void:
	_hud = CanvasLayer.new()
	add_child(_hud)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.add_child(root)
	var title := Label.new()
	title.text = "SUBWAY NEXUS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("#ffffff"))
	title.anchor_left = 0.18
	title.anchor_right = 0.82
	title.anchor_top = 0.075
	title.anchor_bottom = 0.115
	title.offset_top = 0
	title.offset_bottom = 48
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.72, 0.92, 0.8))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	root.add_child(title)
	_wallet_button = _make_button("◈  0 COINS", Vector2(0.04, 0.015), Vector2(0.37, 0.065), root)
	_wallet_button.add_theme_font_size_override("font_size", 13)
	_wallet_button.add_theme_color_override("font_color", Color("#ffd166"))
	_wallet_button.pressed.connect(_show_wallet_page)
	_token_button = _make_button("✦  0 TOKENS", Vector2(0.63, 0.015), Vector2(0.96, 0.065), root)
	_token_button.add_theme_font_size_override("font_size", 13)
	_token_button.add_theme_color_override("font_color", Color("#00e5ff"))
	_token_button.pressed.connect(_show_wallet_page)
	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 17)
	_status_label.anchor_left = 0.08
	_status_label.anchor_right = 0.92
	_status_label.anchor_top = 0.12
	_status_label.anchor_bottom = 0.15
	_status_label.offset_top = 0
	_status_label.offset_bottom = 34
	root.add_child(_status_label)
	_distance_label = Label.new()
	_distance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_distance_label.add_theme_font_size_override("font_size", 16)
	_distance_label.anchor_left = 0.08
	_distance_label.anchor_right = 0.92
	_distance_label.anchor_top = 0.205
	_distance_label.anchor_bottom = 0.235
	_distance_label.offset_top = 0
	_distance_label.offset_bottom = 32
	_distance_label.visible = false
	root.add_child(_distance_label)
	_progress_button = _make_button("SHAHZAD  •  LEVEL 27  •  XP PROGRESS", Vector2(0.08, 0.245), Vector2(0.92, 0.305), root)
	_progress_button.add_theme_font_size_override("font_size", 13)
	_progress_button.add_theme_color_override("font_color", Color("#e7f3ff"))
	_progress_button.pressed.connect(_show_profile_page)
	_season_button = _make_button("SEASON 03  •  NEXUS NIGHT RUN", Vector2(0.08, 0.325), Vector2(0.92, 0.405), root)
	_season_button.add_theme_font_size_override("font_size", 16)
	_season_button.add_theme_color_override("font_color", Color("#ffd166"))
	_season_button.pressed.connect(_on_bottom_navigation.bind("seasons"))
	_event_button = _make_button("✦  LIMITED EVENT  •  NIGHT CIRCUIT", Vector2(0.12, 0.425), Vector2(0.88, 0.505), root)
	_event_button.add_theme_font_size_override("font_size", 14)
	_event_button.add_theme_color_override("font_color", Color("#00e5ff"))
	_event_button.pressed.connect(_show_missions_page)
	_start_button = _make_button("▶  START RUN", Vector2(0.22, 0.555), Vector2(0.78, 0.625), root)
	_start_button.pressed.connect(start_run)
	_character_button = _make_button("✦  CHARACTER GARAGE  •  50 RUNNERS", Vector2(0.10, 0.645), Vector2(0.90, 0.715), root)
	_character_button.add_theme_color_override("font_color", Color(0.0, 0.88, 1.0))
	_character_button.pressed.connect(_show_character_panel)
	for top_item in [
		{"label": "PROFILE", "key": "profile"},
		{"label": "RECORDS", "key": "records"},
		{"label": "CONTROLS", "key": "controls"},
		{"label": "SETTINGS", "key": "settings"}
	]:
		var top_index := _top_nav_buttons.size()
		var top_left := 0.035 + float(top_index) * 0.235
		var top_button := _make_button(top_item.label, Vector2(top_left, 0.145), Vector2(top_left + 0.215, 0.205), root)
		top_button.add_theme_font_size_override("font_size", 12)
		top_button.pressed.connect(_on_top_navigation.bind(String(top_item.key)))
		_top_nav_buttons.append(top_button)
	for quality_index in range(3):
		var quality_names := ["LOW", "BALANCED", "HIGH"]
		var left := 0.12 + float(quality_index) * 0.26
		var quality_button := _make_button(quality_names[quality_index], Vector2(left, 0.755), Vector2(left + 0.24, 0.815), root)
		quality_button.add_theme_font_size_override("font_size", 14)
		quality_button.pressed.connect(_set_graphics_quality.bind(quality_index))
		_graphics_buttons.append(quality_button)
	var bottom_items := [
		{"label": "⌂\nRUN", "key": "run"},
		{"label": "▤\nSEASONS", "key": "seasons"},
		{"label": "✦\nGARAGE", "key": "garage"},
		{"label": "♧\nCREW", "key": "crew"},
		{"label": "◉\nPROFILE", "key": "profile"}
	]
	for bottom_index in range(bottom_items.size()):
		var bottom_left := 0.018 + float(bottom_index) * 0.197
		var bottom_button := _make_button(bottom_items[bottom_index].label, Vector2(bottom_left, 0.895), Vector2(bottom_left + 0.185, 0.985), root)
		bottom_button.add_theme_font_size_override("font_size", 10)
		bottom_button.add_theme_color_override("font_color", Color("#00e5ff"))
		_bottom_nav_buttons.append(bottom_button)
		bottom_button.pressed.connect(_on_bottom_navigation.bind(String(bottom_items[bottom_index].key)))
	_pause_button = _make_button("Ⅱ", Vector2(0.82, 0.04), Vector2(0.97, 0.11), root)
	_pause_button.pressed.connect(toggle_pause)
	_game_over_panel = PanelContainer.new()
	_game_over_panel.name = "GameOverCard"
	_game_over_panel.anchor_left = 0.12
	_game_over_panel.anchor_right = 0.88
	_game_over_panel.anchor_top = 0.405
	_game_over_panel.anchor_bottom = 0.625
	var game_over_style := StyleBoxFlat.new()
	game_over_style.bg_color = Color(0.018, 0.035, 0.065, 0.96)
	game_over_style.border_color = Color(0.0, 0.82, 0.96, 0.9)
	game_over_style.set_border_width_all(2)
	game_over_style.set_corner_radius_all(22)
	game_over_style.content_margin_left = 18
	game_over_style.content_margin_right = 18
	game_over_style.content_margin_top = 12
	game_over_style.content_margin_bottom = 12
	_game_over_panel.add_theme_stylebox_override("panel", game_over_style)
	root.add_child(_game_over_panel)
	var game_over_content := VBoxContainer.new()
	game_over_content.add_theme_constant_override("separation", 8)
	_game_over_panel.add_child(game_over_content)
	var game_over_label := Label.new()
	game_over_label.text = "RUN ENDED"
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 30)
	game_over_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.25))
	game_over_content.add_child(game_over_label)
	var game_over_hint := Label.new()
	game_over_hint.text = "Every run makes you stronger."
	game_over_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_hint.add_theme_font_size_override("font_size", 15)
	game_over_hint.add_theme_color_override("font_color", Color(0.78, 0.88, 0.96))
	game_over_content.add_child(game_over_hint)
	var restart_button := Button.new()
	restart_button.text = "PLAY AGAIN"
	restart_button.custom_minimum_size = Vector2(0, 54)
	restart_button.add_theme_font_size_override("font_size", 19)
	var restart_style := StyleBoxFlat.new()
	restart_style.bg_color = Color(0.0, 0.72, 0.84, 1.0)
	restart_style.set_corner_radius_all(14)
	restart_button.add_theme_stylebox_override("normal", restart_style)
	var restart_hover := restart_style.duplicate() as StyleBoxFlat
	restart_hover.bg_color = Color(0.0, 0.84, 0.94, 1.0)
	restart_button.add_theme_stylebox_override("hover", restart_hover)
	game_over_content.add_child(restart_button)
	restart_button.pressed.connect(start_run)
	_game_over_panel.visible = false
	_build_info_panel(root)
	_build_character_panel(root)


func _set_graphics_quality(quality_index: int) -> void:
	var quality := clampi(quality_index, 0, 2)
	if SettingsService.set_setting("graphics", "quality", quality):
		world_builder.call("apply_graphics_quality", quality)
	_update_graphics_buttons()

func _update_graphics_buttons() -> void:
	var selected_quality := int(SettingsService.get_setting("graphics", "quality", 1))
	var names := ["LOW", "BALANCED", "HIGH"]
	for index in range(_graphics_buttons.size()):
		var button := _graphics_buttons[index]
		var selected := index == selected_quality
		button.text = ("✓  " if selected else "") + names[index]
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color(0.08, 0.15, 0.23, 0.96) if not selected else Color(0.34, 0.25, 0.08, 0.98)
		normal.border_color = Color(0.0, 0.72, 0.84, 0.72) if not selected else Color(1.0, 0.78, 0.25, 1.0)
		normal.set_border_width_all(1 if not selected else 2)
		normal.set_corner_radius_all(12)
		normal.content_margin_left = 8
		normal.content_margin_right = 8
		button.add_theme_stylebox_override("normal", normal)
		button.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0) if not selected else Color(1.0, 0.86, 0.38))

func _build_info_panel(root: Control) -> void:
	_info_panel = PanelContainer.new()
	_info_panel.name = "NexusScreenPanel"
	_info_panel.anchor_left = 0.035
	_info_panel.anchor_top = 0.055
	_info_panel.anchor_right = 0.965
	_info_panel.anchor_bottom = 0.875
	_info_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.008, 0.018, 0.038, 0.985)
	panel_style.border_color = Color(0.0, 0.78, 0.92, 0.92)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(26)
	panel_style.shadow_color = Color(0.0, 0.55, 0.82, 0.22)
	panel_style.shadow_size = 14
	panel_style.content_margin_left = 16
	panel_style.content_margin_right = 16
	panel_style.content_margin_top = 16
	panel_style.content_margin_bottom = 14
	_info_panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(_info_panel)

func _on_top_navigation(key: String) -> void:
	match key:
		"profile":
			_show_info_panel("RUNNER PROFILE", "YOUR NEXUS PROFILE\nSelected runner: %s\nOffline profile is saved on this device." % CharacterCatalog.get_character_name(CharacterCatalog.selected_id))
		"records":
			_show_info_panel("RUN RECORDS", "CURRENT RUN\nScore: %d\nDistance: %dm\nCurrent speed: %.1f" % [int(director.get("score")), int(director.get("distance_meters")), float(director.get("current_speed"))])
		"controls":
			_show_info_panel("RUNNER CONTROLS", "SWIPE LEFT / RIGHT  —  Change lane\nSWIPE UP  —  Jump\nSWIPE DOWN  —  Slide\nTap pause during a run to pause or resume.")
		"settings":
			_show_info_panel("GAME SETTINGS", "GRAPHICS QUALITY\nChoose LOW, BALANCED or HIGH from the three controls on the home screen. Your choice is saved locally.")


func _show_wallet_page() -> void:
	_show_info_panel("NEXUS WALLET", "COINS  •  0\nYour coin balance will appear here after the economy phase.\n\nTOKENS  •  0\nSeason tokens and premium currency are visual placeholders in this UI phase.\n\nWALLET STATUS\nOffline demo interface • No purchases • No real-money features.")

func _show_profile_page() -> void:
	_show_info_panel("RUNNER PROFILE", "SHAHZAD  •  LEVEL 27\nYour runner identity and level preview.\n\nXP PROGRESS\nCurrent XP bar and next-level milestone are visual demo elements.\n\nRUN STATS\nBest score, total distance, coins collected and completed runs will connect during the progression phase.")

func _show_missions_page() -> void:
	_show_info_panel("NIGHT CIRCUIT  /  MISSIONS", "DAILY RUN CHALLENGE\nComplete a clean run and explore all three lanes.\n\nCOLLECTOR CHALLENGE\nGather coins along the route. Progress is a visual demo in this UI phase.\n\nSEASON OBJECTIVES\nDubai Skyline • Pakistan Heritage • Nexus Night Run")

func _on_bottom_navigation(key: String) -> void:
	match key:
		"run":
			if GameStateMachine.current_state == GameStateMachine.State.MENU:
				start_run()
			else:
				_update_hud()
		"seasons":
			_show_info_panel("NEXUS SEASONS", "SEASON 01 • DUBAI — SKY RUN WEEK\nSeason missions and city rewards.\n\nSEASON 02 • PAKISTAN — LANTERN NIGHT FESTIVAL\nExplore the Walled City and collect lantern coins.")
		"garage":
			_show_character_panel()
		"crew":
			_show_info_panel("NEXUS CREW", "YOUR RUNNER CREW\nChoose a runner in Garage and build your collection.\nMore crew features will unlock as the game grows.")
		"profile":
			_show_info_panel("RUNNER PROFILE", "SHAHZAD • LEVEL 27\nYour progress is saved offline on this device.\n\nBest score: %d\nDistance: %dm\nSelected runner: %s" % [int(director.get("score")), int(director.get("distance_meters")), CharacterCatalog.get_character_name(CharacterCatalog.selected_id)])

func _show_info_panel(title_text: String, body_text: String) -> void:
	if is_instance_valid(_character_panel):
		_character_panel.visible = false
	if not is_instance_valid(_info_panel):
		return
	for child in _info_panel.get_children():
		_info_panel.remove_child(child)
		child.free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	_info_panel.add_child(content)
	var sections := body_text.split("\n\n", false)
	var title_label := Label.new()
	title_label.text = title_text
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 25)
	title_label.add_theme_color_override("font_color", Color("#ffd166"))
	title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.7, 0.9, 0.45))
	content.add_child(title_label)
	var summary_label := Label.new()
	summary_label.text = sections[0] if not sections.is_empty() else body_text
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_label.add_theme_font_size_override("font_size", 15)
	summary_label.add_theme_color_override("font_color", Color("#e8f2ff"))
	content.add_child(summary_label)
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 2)
	divider.color = Color(0.0, 0.78, 0.92, 0.72)
	content.add_child(divider)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var cards := VBoxContainer.new()
	cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("separation", 10)
	scroll.add_child(cards)
	for section_index in range(1, sections.size()):
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_style := StyleBoxFlat.new()
		card_style.bg_color = Color(0.025, 0.055, 0.09, 0.98)
		card_style.border_color = Color("#f2bd55") if section_index == 0 else Color("#087f9d")
		card_style.set_border_width_all(1)
		card_style.set_corner_radius_all(17)
		card_style.content_margin_left = 14
		card_style.content_margin_right = 14
		card_style.content_margin_top = 12
		card_style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", card_style)
		cards.add_child(card)
		var card_label := Label.new()
		card_label.text = sections[section_index].strip_edges()
		card_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card_label.add_theme_font_size_override("font_size", 15)
		card_label.add_theme_color_override("font_color", Color("#e8f2ff"))
		card.add_child(card_label)
	if title_text == "NEXUS SEASONS":
		_add_page_action(cards, "SEASON 01  •  DUBAI", "SEASON 01  /  DUBAI", "SKY RUN WEEK\nBurj Khalifa skyline • Golden-hour metro district\n\nMISSION PREVIEW\nCollect skyline tokens, clear rooftop routes and explore the Dubai station.\n\nUNLOCK PROGRESS\nSeason rewards and progress are visual demo data in this UI phase.")
		_add_page_action(cards, "SEASON 02  •  PAKISTAN", "SEASON 02  /  PAKISTAN", "LANTERN NIGHT FESTIVAL\nBadshahi Mosque • Walled City heritage route\n\nMISSION PREVIEW\nExplore the illuminated old city, discover heritage landmarks and collect festival tokens.\n\nUNLOCK PROGRESS\nSeason rewards and progress are visual demo data in this UI phase.")
		_add_page_action(cards, "MISSIONS  •  VIEW CHALLENGES", "NIGHT CIRCUIT  /  MISSIONS", "DAILY RUN CHALLENGE\nComplete a clean run and explore all three lanes.\n\nCOLLECTOR CHALLENGE\nGather coins along the route. Progress is a visual demo in this UI phase.\n\nSEASON OBJECTIVES\nDubai Skyline • Pakistan Heritage • Nexus Night Run")
	if title_text == "NEXUS CREW":
		_add_page_action(cards, "CREW COLLECTION", "CREW COLLECTION", "RUNNER LINEUP\nYour selected runner leads the crew.\n\nTEAM ROLES\nRacer • Scout • Mechanic • Champion\n\nCollection cards are visual placeholders until the progression phase.")
	if title_text == "RUNNER PROFILE":
		_add_page_action(cards, "ACHIEVEMENTS  •  PREVIEW", "ACHIEVEMENTS", "FIRST RUN\nComplete your first run.\n\nDISTANCE MASTER\nExplore longer routes.\n\nCOLLECTOR\nDiscover coins and seasonal tokens.\n\nAchievement states are demo-only in the UI foundation.")
	if title_text == "GAME SETTINGS":
		_add_page_action(cards, "AUDIO SETTINGS", "AUDIO SETTINGS", "MUSIC VOLUME\nMusic level preview • 80%\n\nSOUND EFFECTS\nEffects level preview • 90%\n\nAudio controls are visual placeholders in this UI phase.")
		_add_page_action(cards, "DISPLAY & GRAPHICS", "DISPLAY & GRAPHICS", "QUALITY PRESETS\nLow • Balanced • High\n\nVISUAL OPTIONS\nGlow • Weather • Camera effects\n\nThe existing quality selector is available on the home screen.")
		_add_page_action(cards, "CONTROL GUIDE", "RUNNER CONTROLS", "SWIPE LEFT / RIGHT\nChange lanes.\n\nSWIPE UP\nJump over low barriers.\n\nSWIPE DOWN\nSlide under overhead gates.")
	if title_text == "NIGHT CIRCUIT  /  MISSIONS":
		_add_page_action(cards, "REWARDS  •  PREVIEW", "REWARDS", "RUN REWARD\nCoins and season tokens preview.\n\nMILESTONE REWARD\nUnlock badges and runner cosmetics.\n\nAll reward values are demo content until the progression phase.")
	if title_text == "SEASON 01  /  DUBAI" or title_text == "SEASON 02  /  PAKISTAN":
		_add_page_action(cards, "SEASON MISSIONS", "NIGHT CIRCUIT  /  MISSIONS", "DAILY RUN CHALLENGE\nComplete a clean run and explore all three lanes.\n\nCOLLECTOR CHALLENGE\nGather coins along the route.\n\nSeason objectives are visual demo content.")
	var close_button := Button.new()
	close_button.text = "←  BACK"
	close_button.custom_minimum_size = Vector2(0, 50)
	close_button.add_theme_font_size_override("font_size", 16)
	var close_style := StyleBoxFlat.new()
	close_style.bg_color = Color(0.12, 0.095, 0.035, 1.0)
	close_style.border_color = Color("#ffd166")
	close_style.set_border_width_all(1)
	close_style.set_corner_radius_all(14)
	close_button.add_theme_stylebox_override("normal", close_style)
	close_button.add_theme_color_override("font_color", Color("#ffe2a0"))
	close_button.pressed.connect(func() -> void:
		_info_panel.visible = false
		_update_hud()
	)
	content.add_child(close_button)
	_info_panel.visible = true
	_wallet_button.visible = false
	_token_button.visible = false
	_progress_button.visible = false
	_start_button.visible = false
	_character_button.visible = false
	_season_button.visible = false
	_event_button.visible = false
	_set_navigation_visible(false)


func _add_page_action(parent: VBoxContainer, label_text: String, target_title: String, target_body: String) -> void:
	var action_button := Button.new()
	action_button.text = label_text
	action_button.custom_minimum_size = Vector2(0, 48)
	action_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_button.add_theme_font_size_override("font_size", 14)
	var action_style := StyleBoxFlat.new()
	action_style.bg_color = Color(0.035, 0.12, 0.17, 1.0)
	action_style.border_color = Color("#00d9f5")
	action_style.set_border_width_all(1)
	action_style.set_corner_radius_all(13)
	action_button.add_theme_stylebox_override("normal", action_style)
	var action_hover := action_style.duplicate() as StyleBoxFlat
	action_hover.bg_color = Color(0.09, 0.19, 0.22, 1.0)
	action_hover.border_color = Color("#ffd166")
	action_button.add_theme_stylebox_override("hover", action_hover)
	action_button.add_theme_color_override("font_color", Color("#eaf8ff"))
	action_button.pressed.connect(_show_info_panel.bind(target_title, target_body))
	parent.add_child(action_button)

func _build_character_panel(root: Control) -> void:
	_character_panel = PanelContainer.new()
	_character_panel.anchor_left = 0.025
	_character_panel.anchor_top = 0.075
	_character_panel.anchor_right = 0.975
	_character_panel.anchor_bottom = 0.925
	_character_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.06, 0.98)
	style.border_color = Color(1.0, 0.78, 0.18, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(20)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	_character_panel.add_theme_stylebox_override("panel", style)
	root.add_child(_character_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	_character_panel.add_child(content)
	var heading := Label.new()
	heading.text = "NEXUS VIP CHARACTER VAULT"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 20)
	heading.add_theme_color_override("font_color", Color(1.0, 0.78, 0.18))
	content.add_child(heading)
	_character_status = Label.new()
	_character_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_character_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_character_status.add_theme_font_size_override("font_size", 12)
	_character_status.text = "50 UNIQUE RUNNERS  •  3D PREVIEW  •  OFFLINE"
	content.add_child(_character_status)
	var preview_container := SubViewportContainer.new()
	preview_container.custom_minimum_size = Vector2(0, 112)
	preview_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_container.stretch = true
	content.add_child(preview_container)
	var preview_viewport := SubViewport.new()
	preview_viewport.size = Vector2i(480, 220)
	preview_viewport.own_world_3d = true
	preview_viewport.transparent_bg = true
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview_container.add_child(preview_viewport)
	var preview_world := Node3D.new()
	preview_viewport.add_child(preview_world)
	var preview_camera := Camera3D.new()
	preview_camera.position = Vector3(0, 2.05, 4.8)
	preview_camera.current = true
	preview_world.add_child(preview_camera)
	preview_camera.look_at_from_position(preview_camera.position, Vector3(0, 1.0, 0), Vector3.UP)
	var preview_light := DirectionalLight3D.new()
	preview_light.rotation_degrees = Vector3(-28, -24, 0)
	preview_light.light_energy = 1.35
	preview_world.add_child(preview_light)
	var preview_fill := OmniLight3D.new()
	preview_fill.position = Vector3(2.0, 2.2, 2.0)
	preview_fill.light_energy = 0.7
	preview_fill.omni_range = 7.0
	preview_world.add_child(preview_fill)
	_character_preview_visual = Node3D.new()
	_character_preview_visual.name = "VIPCharacterPreview"
	preview_world.add_child(_character_preview_visual)
	_load_character_preview(CharacterCatalog.selected_id)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(scroll)
	_character_grid = GridContainer.new()
	_character_grid.columns = 2
	_character_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_character_grid.add_theme_constant_override("h_separation", 8)
	_character_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_character_grid)
	for character_id in CharacterCatalog.CHARACTER_COUNT:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(0, 156)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_style := StyleBoxFlat.new()
		card_style.bg_color = Color(0.025, 0.045, 0.085, 0.99)
		card_style.border_color = Color(0.78, 0.56, 0.18, 0.72)
		card_style.set_border_width_all(1)
		card_style.set_corner_radius_all(14)
		card_style.content_margin_left = 7
		card_style.content_margin_right = 7
		card_style.content_margin_top = 7
		card_style.content_margin_bottom = 7
		card.add_theme_stylebox_override("panel", card_style)
		_character_grid.add_child(card)
		var card_content := VBoxContainer.new()
		card_content.add_theme_constant_override("separation", 5)
		card.add_child(card_content)
		var portrait := _make_character_thumbnail(character_id)
		card_content.add_child(portrait)
		var character_name := Label.new()
		character_name.text = CharacterCatalog.get_character_name(character_id)
		character_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		character_name.add_theme_font_size_override("font_size", 12)
		character_name.add_theme_color_override("font_color", Color(0.88, 0.93, 1.0))
		card_content.add_child(character_name)
		var button := Button.new()
		button.text = "UNLOCKED • SELECT" if character_id != CharacterCatalog.selected_id else "★ ACTIVE RUNNER"
		button.custom_minimum_size = Vector2(0, 34)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 12)
		var select_style := StyleBoxFlat.new()
		select_style.bg_color = Color(0.075, 0.13, 0.19, 1.0)
		select_style.border_color = Color(0.0, 0.78, 0.92, 0.85)
		select_style.set_border_width_all(1)
		select_style.set_corner_radius_all(10)
		button.add_theme_stylebox_override("normal", select_style)
		var select_hover := select_style.duplicate() as StyleBoxFlat
		select_hover.bg_color = Color(0.12, 0.2, 0.25, 1.0)
		select_hover.border_color = Color(1.0, 0.8, 0.3, 1.0)
		button.add_theme_stylebox_override("hover", select_hover)
		button.add_theme_color_override("font_color", Color(1.0, 0.84, 0.38))
		button.pressed.connect(_select_character.bind(character_id))
		card_content.add_child(button)
	var close_button := Button.new()
	close_button.text = "BACK TO GAME"
	close_button.custom_minimum_size = Vector2(0, 40)
	close_button.pressed.connect(func() -> void:
		_character_panel.visible = false
		_update_hud()
	)
	content.add_child(close_button)
	_refresh_character_status()

func _make_character_thumbnail(character_id: int) -> SubViewportContainer:
	# Render each identity once, then freeze the viewport to limit mobile GPU cost.
	var container := SubViewportContainer.new()
	container.custom_minimum_size = Vector2(0, 84)
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.stretch = true
	var viewport := SubViewport.new()
	viewport.size = Vector2i(112, 128)
	viewport.own_world_3d = true
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	container.add_child(viewport)
	var portrait_world := Node3D.new()
	viewport.add_child(portrait_world)
	var portrait_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.012, 0.025, 0.05)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.42, 0.52, 0.68)
	environment.ambient_light_energy = 0.55
	portrait_environment.environment = environment
	portrait_world.add_child(portrait_environment)
	var halo := MeshInstance3D.new()
	var halo_mesh := TorusMesh.new()
	halo_mesh.inner_radius = 0.76
	halo_mesh.outer_radius = 0.82
	halo.mesh = halo_mesh
	halo.position = Vector3(0.0, 1.05, -0.42)
	var halo_material := StandardMaterial3D.new()
	var halo_colors := [Color("#00d9ff"), Color("#ffd166"), Color("#ff4d6d"), Color("#8ac926"), Color("#9b5de5")]
	halo_material.albedo_color = halo_colors[character_id % halo_colors.size()]
	halo_material.emission_enabled = true
	halo_material.emission = halo_colors[character_id % halo_colors.size()] * 0.65
	halo_material.metallic = 0.55
	halo_material.roughness = 0.24
	halo.material_override = halo_material
	portrait_world.add_child(halo)
	var portrait_camera := Camera3D.new()
	portrait_camera.position = Vector3(0.0, 1.15, 4.1)
	portrait_camera.current = true
	portrait_world.add_child(portrait_camera)
	portrait_camera.look_at_from_position(portrait_camera.position, Vector3(0.0, 1.0, 0.0), Vector3.UP)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-24.0, -20.0, 0.0)
	key_light.light_energy = 1.25
	portrait_world.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(1.4, 1.8, 2.0)
	fill_light.light_energy = 0.45
	fill_light.omni_range = 5.0
	portrait_world.add_child(fill_light)
	var visual := _create_character_model(character_id, false)
	if visual != null:
		portrait_world.add_child(visual)
	return container
func _show_character_panel() -> void:
	if is_instance_valid(_info_panel):
		_info_panel.visible = false
	if not is_instance_valid(_character_panel):
		return
	_character_panel.visible = true
	_wallet_button.visible = false
	_token_button.visible = false
	_progress_button.visible = false
	_start_button.visible = false
	_season_button.visible = false
	_event_button.visible = false
	_set_navigation_visible(false)
	_refresh_character_status()

func _select_character(character_id: int) -> void:
	if CharacterCatalog.select_character(character_id):
		_refresh_character_status()

func _on_character_selected(character_id: int) -> void:
	_refresh_character_status()
	if _character_status != null:
		_character_status.text = "Selected: %s • Saved on this device" % CharacterCatalog.get_character_name(character_id)

func _load_character_preview(character_id: int) -> void:
	if not is_instance_valid(_character_preview_visual):
		return
	for child in _character_preview_visual.get_children():
		child.queue_free()
	var model := _create_character_model(character_id, true)
	if model != null:
		_character_preview_visual.add_child(model)

func _create_character_model(character_id: int, animate_idle: bool) -> Node3D:
	var model_path := CharacterCatalog.get_character_model_path(character_id)
	var model_scene := load(model_path) as PackedScene
	if model_scene == null:
		push_error("Missing character asset: " + model_path)
		return null
	var model := model_scene.instantiate() as Node3D
	if model == null:
		push_error("Character asset root must be Node3D: " + model_path)
		return null
	model.name = "RunnerModel_%02d" % character_id
	var player := _find_character_animation_player(model)
	if player != null:
		if animate_idle:
			for animation_name in player.get_animation_list():
				if String(animation_name).to_lower().contains("parado"):
					player.play(animation_name)
					break
		else:
			player.stop()
	return model

func _find_character_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_character_animation_player(child)
		if found != null:
			return found
	return null
func _refresh_character_status() -> void:
	if is_instance_valid(_character_preview_visual):
		_load_character_preview(CharacterCatalog.selected_id)
	if _character_status != null:
		_character_status.text = "Selected: %s • 50 original offline runners" % CharacterCatalog.get_character_name(CharacterCatalog.selected_id)
	if _character_grid != null:
		for character_id in range(_character_grid.get_child_count()):
			var card := _character_grid.get_child(character_id) as PanelContainer
			if card == null:
				continue
			var content := card.get_child(0) as VBoxContainer
			if content == null or content.get_child_count() < 3:
				continue
			var select_button := content.get_child(2) as Button
			if select_button != null:
				select_button.text = "★ ACTIVE RUNNER" if character_id == CharacterCatalog.selected_id else "UNLOCKED • SELECT"
			var card_style := StyleBoxFlat.new()
			var selected := character_id == CharacterCatalog.selected_id
			card_style.bg_color = Color(0.12, 0.105, 0.055, 0.99) if selected else Color(0.035, 0.075, 0.12, 0.98)
			card_style.border_color = Color(1.0, 0.78, 0.2, 1.0) if selected else Color(0.0, 0.72, 0.9, 0.55)
			card_style.set_border_width_all(2 if selected else 1)
			card_style.set_corner_radius_all(14)
			card_style.content_margin_left = 7
			card_style.content_margin_right = 7
			card_style.content_margin_top = 7
			card_style.content_margin_bottom = 7
			card.add_theme_stylebox_override("panel", card_style)

func _make_button(label_text: String, top_left: Vector2, bottom_right: Vector2, parent: Control) -> Button:
	var button := Button.new()
	button.text = label_text
	button.anchor_left = top_left.x
	button.anchor_top = top_left.y
	button.anchor_right = bottom_right.x
	button.anchor_bottom = bottom_right.y
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", Color(0.9, 0.96, 1.0))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.86, 0.38))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.025, 0.07, 0.12, 0.94)
	normal.border_color = Color(0.0, 0.78, 0.9, 0.8)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(15)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.02, 0.16, 0.22, 0.98)
	hover.border_color = Color(0.0, 0.9, 1.0, 1.0)
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.28, 0.2, 0.06, 0.98)
	pressed.border_color = Color(1.0, 0.78, 0.25, 1.0)
	button.add_theme_stylebox_override("pressed", pressed)
	parent.add_child(button)
	return button

func start_run() -> void:
	if GameStateMachine.current_state == GameStateMachine.State.PAUSED:
		GameStateMachine.transition_to(GameStateMachine.State.RUNNING)
	else:
		runner.call("reset_runner")
		director.call("start_run")
		if GameStateMachine.current_state != GameStateMachine.State.RUNNING:
			GameStateMachine.transition_to(GameStateMachine.State.RUNNING)
	_update_hud()

func toggle_pause() -> void:
	if GameStateMachine.current_state == GameStateMachine.State.RUNNING:
		GameStateMachine.transition_to(GameStateMachine.State.PAUSED)
		_update_hud()
		_show_info_panel("RUN PAUSED", "TAKE A BREATHER\nYour run is safely paused.\n\nCONTINUE RUN\nClose this panel, then tap RESUME.\n\nRUN CONTROLS\nSwipe left/right to change lanes, up to jump and down to slide.")
	elif GameStateMachine.current_state == GameStateMachine.State.PAUSED:
		GameStateMachine.transition_to(GameStateMachine.State.RUNNING)
		_update_hud()

func _on_obstacle_hit(_kind: StringName) -> void:
	if GameStateMachine.is_running():
		GameStateMachine.transition_to(GameStateMachine.State.GAME_OVER)
		EventBus.run_finished.emit(int(director.get("score")), float(director.get("distance_meters")))
		_update_hud()

func _on_player_hit(_kind: StringName) -> void:
	_on_obstacle_hit(_kind)

func _on_stats_updated(distance_value: float, score_value: int, speed_value: float, difficulty_value: int) -> void:
	if _distance_label != null:
		_distance_label.text = "DISTANCE %dm   •   SCORE %d   •   SPEED %.1f   •   LEVEL %d" % [int(distance_value), score_value, speed_value, difficulty_value]

func _update_hud() -> void:
	if _status_label == null:
		return
	match GameStateMachine.current_state:
		GameStateMachine.State.MENU:
			_status_label.text = "YOUR NEXT RUN STARTS HERE  •  SWIPE TO PLAY"
			_wallet_button.visible = true
			_token_button.visible = true
			_progress_button.visible = true
			_distance_label.visible = false
			_start_button.text = "▶  START RUN"
			_season_button.visible = true
			_event_button.visible = true
			_start_button.visible = true
			_character_button.visible = true
			_game_over_panel.visible = false
			_pause_button.visible = false
			_set_graphics_controls_visible(true)
			_set_navigation_visible(true)
		GameStateMachine.State.RUNNING:
			_status_label.text = "RUNNING  •  Swipe / A-D / Space / S"
			_wallet_button.visible = false
			_token_button.visible = false
			_progress_button.visible = false
			_distance_label.visible = true
			_season_button.visible = false
			_event_button.visible = false
			_start_button.visible = false
			_character_button.visible = false
			_game_over_panel.visible = false
			_pause_button.visible = true
			_set_graphics_controls_visible(false)
			_set_navigation_visible(false)
		GameStateMachine.State.PAUSED:
			_status_label.text = "PAUSED  •  Tap RESUME or press Escape"
			_wallet_button.visible = false
			_token_button.visible = false
			_progress_button.visible = false
			_distance_label.visible = true
			_season_button.visible = false
			_event_button.visible = false
			_start_button.text = "RESUME"
			_start_button.visible = true
			_character_button.visible = false
			_game_over_panel.visible = false
			_pause_button.visible = true
			_set_graphics_controls_visible(false)
			_set_navigation_visible(false)
		GameStateMachine.State.GAME_OVER:
			_status_label.text = "Obstacle hit! Ready for another run?"
			_wallet_button.visible = false
			_token_button.visible = false
			_progress_button.visible = false
			_distance_label.visible = true
			_season_button.visible = false
			_event_button.visible = false
			_start_button.visible = false
			_character_button.visible = false
			_game_over_panel.visible = true
			_pause_button.visible = false
			_set_graphics_controls_visible(false)
			_set_navigation_visible(false)

func _set_navigation_visible(should_show: bool) -> void:
	for button in _top_nav_buttons:
		if is_instance_valid(button):
			button.visible = should_show
	for button in _bottom_nav_buttons:
		if is_instance_valid(button):
			button.visible = should_show
	if is_instance_valid(_info_panel) and not should_show and (GameStateMachine.current_state == GameStateMachine.State.RUNNING or GameStateMachine.current_state == GameStateMachine.State.GAME_OVER):
		_info_panel.visible = false

func _set_graphics_controls_visible(should_show: bool) -> void:
	for button in _graphics_buttons:
		if is_instance_valid(button):
			button.visible = should_show
