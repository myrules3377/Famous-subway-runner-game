extends SceneTree
## Phase 4 procedural world, weather, quality and recycling regression tests.

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures: Array[String] = []
	var packed := load("res://scenes/boot.tscn") as PackedScene
	if packed == null:
		_finish(["Main scene could not be loaded"])
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	await physics_frame
	var world: Node = game.get_node_or_null("WorldBuilder")
	var runner: Node3D = game.get_node_or_null("Runner") as Node3D
	if runner != null:
		var character_visual := runner.get_node_or_null("SelectedVIPCharacter")
		if character_visual == null:
			failures.append("Selected imported VIP 3D character is missing from the runner")
		elif _find_skeleton(character_visual) == null:
			failures.append("Runner character is missing its imported humanoid skeleton")
	var character_preview := game.get("_character_preview_visual") as Node3D
	if character_preview == null or character_preview.get_child_count() < 1:
		failures.append("Character Garage must show the selected imported 3D character in its live preview")
	elif _find_skeleton(character_preview) == null:
		failures.append("Character Garage live preview is missing its imported humanoid skeleton")
	var character_grid := game.get("_character_grid") as GridContainer
	if character_grid == null:
		failures.append("Character Garage visual card grid is missing")
	elif character_grid.get_child_count() != 50:
		failures.append("Character Garage must render exactly 50 visual selection cards")
	else:
		for card in character_grid.get_children():
			if not card is PanelContainer or card.get_child_count() != 1:
				failures.append("Every character must use a visual card container")
				break
			var card_content := card.get_child(0) as VBoxContainer
			if card_content == null or card_content.get_child_count() < 3:
				failures.append("Character card must include 3D portrait, name and select action")
				break
			var portrait_container := card_content.get_child(0) as SubViewportContainer
			if portrait_container == null or portrait_container.get_child_count() != 1:
				failures.append("Every runner card must contain a 3D portrait viewport")
				break
			var portrait_viewport := portrait_container.get_child(0) as SubViewport
			if portrait_viewport == null or portrait_viewport.get_child_count() != 1:
				failures.append("Runner portrait viewport is missing its 3D scene")
				break
			var portrait_world := portrait_viewport.get_child(0) as Node3D
			if portrait_world == null or _find_skeleton(portrait_world) == null:
				failures.append("Runner portrait does not contain its imported rigged 3D character")
				break
	var top_nav_buttons := game.get("_top_nav_buttons") as Array
	var bottom_nav_buttons := game.get("_bottom_nav_buttons") as Array
	if top_nav_buttons.size() != 4:
		failures.append("Home HUD must expose four working top navigation controls")
	else:
		for button in top_nav_buttons:
			if not button.visible:
				failures.append("Top navigation controls must be visible on the home screen")
				break
	if bottom_nav_buttons.size() != 5:
		failures.append("Home HUD must expose five Canva-matched bottom navigation controls")
	else:
		var expected_tabs := ["⌂\nRUN", "▤\nSEASONS", "✦\nGARAGE", "♧\nCREW", "◉\nPROFILE"]
		for index in range(bottom_nav_buttons.size()):
			var button := bottom_nav_buttons[index] as Button
			if not button.visible:
				failures.append("Bottom navigation controls must be visible on the home screen")
				break
			if button.text != expected_tabs[index]:
				failures.append("Bottom navigation label/order does not match the Canva reference")
				break
	var info_panel := game.get("_info_panel") as Control
	if info_panel == null:
		failures.append("Top navigation destination panel is missing")
	else:
		game.call("_on_top_navigation", "profile")
		if not info_panel.visible:
			failures.append("Profile top navigation did not open its information panel")
		game.call("_on_top_navigation", "records")
		if not info_panel.visible:
			failures.append("Records top navigation did not open its information panel")
		elif info_panel.get_child_count() != 1:
			failures.append("Switching information panels must remove stale content immediately.")
		else:
			var records_content := info_panel.get_child(0) as VBoxContainer
			if records_content == null or records_content.get_child_count() < 2 or not String((records_content.get_child(1) as Label).text).begins_with("CURRENT RUN"):
				failures.append("Records panel must accurately identify its values as the current run, not a saved best record.")
		game.call("_on_top_navigation", "controls")
		if not info_panel.visible:
			failures.append("Controls top navigation did not open its information panel")
		var character_panel := game.get("_character_panel") as Control
		game.call("_show_character_panel")
		if character_panel == null or not character_panel.visible or info_panel.visible:
			failures.append("Opening Character Garage must close the top-navigation information panel.")
		game.call("_on_top_navigation", "settings")
		if not info_panel.visible or (character_panel != null and character_panel.visible):
			failures.append("Opening Settings must close Character Garage and show only the information panel.")
		info_panel.visible = false
	var graphics_buttons := game.get("_graphics_buttons") as Array
	if graphics_buttons.size() != 3:
		failures.append("Main menu must expose Low, Balanced and High graphics controls")
	else:
		for button in graphics_buttons:
			if not button.visible:
				failures.append("Graphics quality controls must be visible in the main menu")
				break
	var game_over_panel := game.get("_game_over_panel") as Control
	var pause_button := game.get("_pause_button") as Control
	var state_machine := root.get_node_or_null("GameStateMachine") as Node
	if state_machine == null:
		failures.append("GameStateMachine autoload is missing from the test scene")
	else:
		# State enum values: MENU=1, RUNNING=2, PAUSED=3, GAME_OVER=4.
		if not bool(state_machine.call("transition_to", 2)):
			failures.append("Could not enter running state for HUD visibility test")
	game.call("_update_hud")
	if game_over_panel != null and game_over_panel.visible:
		failures.append("Game-over card must be hidden during gameplay")
	if pause_button != null and not pause_button.visible:
		failures.append("Pause control must be visible during gameplay")
	if graphics_buttons.size() == 3:
		for button in graphics_buttons:
			if button.visible:
				failures.append("Graphics controls must not cover the runner during gameplay")
				break
	for button in top_nav_buttons:
		if button.visible:
			failures.append("Top navigation must hide during gameplay")
			break
	for button in bottom_nav_buttons:
		if button.visible:
			failures.append("Bottom navigation must hide during gameplay")
			break
	if state_machine != null:
		state_machine.call("transition_to", 4)
	game.call("_update_hud")
	if game_over_panel == null or not game_over_panel.visible:
		failures.append("Game-over card must be visible after a collision")
	if pause_button != null and pause_button.visible:
		failures.append("Pause control must be hidden on the game-over screen")
	for button in top_nav_buttons:
		if button.visible:
			failures.append("Top navigation must be hidden on the game-over screen")
			break
	for button in bottom_nav_buttons:
		if button.visible:
			failures.append("Bottom navigation must be hidden on the game-over screen")
			break
	if graphics_buttons.size() == 3:
		for button in graphics_buttons:
			if button.visible:
				failures.append("Graphics controls must be hidden on the game-over screen")
				break
	if world == null:
		failures.append("WorldBuilder is missing from the main scene")
	else:
		if int(world.call("get_segment_count")) != 3:
			failures.append("WorldBuilder must maintain exactly three reusable segments")
		if int(world.call("get_instanced_mesh_count")) < 12:
			failures.append("World does not use enough GPU-instanced scenery groups")
		if not bool(world.call("set_weather_mode", &"rain")):
			failures.append("Rain weather mode could not be enabled")
		if not bool(world.call("set_weather_mode", &"snow")):
			failures.append("Snow weather mode could not be enabled")
		if StringName(world.call("get_weather_mode")) != &"snow":
			failures.append("Snow mode was not persisted in the weather controller")
		if not bool(world.call("set_weather_mode", &"dust")):
			failures.append("Dust weather mode could not be enabled")
		if bool(world.call("set_weather_mode", &"volcanic")):
			failures.append("Unsupported weather mode was accepted")
		world.call("apply_graphics_quality", 0)
		if int(world.call("get_graphics_quality")) != 0:
			failures.append("Low graphics quality was not applied")
		world.call("apply_graphics_quality", 2)
		if int(world.call("get_graphics_quality")) != 2:
			failures.append("High graphics quality was not applied")
		game.call("_set_graphics_quality", 0)
		if int(world.call("get_graphics_quality")) != 0:
			failures.append("Main-menu Low graphics control did not apply")
		game.call("_set_graphics_quality", 2)
		if int(world.call("get_graphics_quality")) != 2:
			failures.append("Main-menu High graphics control did not apply")
		game.call("_set_graphics_quality", 1)
		if int(world.call("get_graphics_quality")) != 1:
			failures.append("Balanced graphics quality was not restored")
		if runner != null:
			runner.position.z = -130.0
			world.call("_process", 0.016)
			if int(world.call("get_recycle_count")) < 1:
				failures.append("World segment did not recycle after the runner passed it")
			if int(world.call("get_segment_count")) != 3:
				failures.append("World segment recycling changed the segment pool size")
			var segment_nodes := world.get("_segments") as Array
			if segment_nodes.size() == 3:
				for segment in segment_nodes:
					if segment.get_child_count() < 12:
						failures.append("A recycled world segment lost its environment geometry")
						break
		else:
			failures.append("Runner reference is missing from main scene")
	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS: Phase 4 world segments, GPU instancing, weather, quality tiers and recycling.")
		quit(0)
	else:
		for failure in failures:
			push_error("FAIL: " + failure)
		quit(1)

func _finish(failures: Array[String]) -> void:
	for failure in failures:
		push_error("FAIL: " + failure)
	quit(1)

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null
