extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await physics_frame
	assert(game.pads.size() == 31)
	assert(get_nodes_in_group("checkpoints").size() == 10)
	var prior := -1.0
	for i in range(1,31):
		assert(game.pads[i].position.y > prior)
		prior = game.pads[i].position.y
	game.start()
	game.player.autopilot = true
	var last := 0
	for frame in range(18000):
		game.player.autopilot_target = game.pads[mini(game.last_pad+1,30)].global_position
		await physics_frame
		if game.last_pad != last:
			last = game.last_pad
			print("landed ",last," checkpoint ",game.checkpoint," falls ",game.falls)
		if game.won: break
		if frame % 1200 == 1199: print("progress pos=",game.player.position," velocity=",game.player.velocity)
	assert(game.won and game.checkpoint == 10,"Full physical route must be completable")
	print("PASS: physically climbed all 30 pads and saved all 10 checkpoints. Falls=",game.falls)
	assert(game.hearts == 5,"Clean completion should preserve five hearts")
	game.start()
	assert(game.hearts == 5 and game.checkpoint == 0)
	print("PASS: victory replay resets to normal starting platform above the base")
	game.queue_free()
	await process_frame
	quit()
