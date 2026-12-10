extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await physics_frame
	assert(game.home.visible and not game.hud_layer.visible and not game.running)
	assert(game.home.cards.size() == 5)
	for level in range(5):
		# Activate the actual level-card signal, then the start callback.
		game.home.cards[level].pressed.emit()
		assert(game.current_level == level and game.pads.size() == 31)
		assert(get_nodes_in_group("checkpoints").size() == 10)
		game.home.play_button.pressed.emit()
		assert(game.running and game.player.enabled and not game.home.visible)
		assert(game.hearts == 5 and game.checkpoint == 0)
		game.player.autopilot = true
		for tick in range(18000):
			game.player.autopilot_target = game.pads[mini(game.last_pad+1,30)].global_position
			await physics_frame
			if game.won: break
			if game.lost: break
		assert(game.won and game.checkpoint == 10,"Cannot complete level " + str(level+1))
		assert(game.hearts > 0,"Completed level must have a remaining heart")
		assert(game.completed_levels[level])
		print("PASS level ",level+1," ",game.LEVELS[level].name," -- 30 landings / 10 checkpoints; hearts=",game.hearts," falls=",game.falls)
		if level < 4:
			game.play_button.pressed.emit()
			assert(game.current_level == level+1 and game.running and game.checkpoint == 0)
			game.open_home()
			await process_frame
		else:
			game.play_button.pressed.emit()
			assert(game.current_level == 4 and game.running and game.checkpoint == 0)
	game.open_home()
	assert(game.home.visible and not game.running)
	print("PASS: title screen, five level cards, play, next level, replay and return to selector")
	game.queue_free()
	await process_frame
	quit()
