extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await physics_frame
	game.start()
	for tick in range(20): await physics_frame
	assert(absf(game.player.position.y-3.0) < .15,"Must start on normal platform above base")
	assert(game.hearts == 5 and not game.falling)
	game.begin_fall()
	var initial_caught := false
	for tick in range(1000):
		await physics_frame
		if game.returning: initial_caught = true
		if initial_caught and not game.falling and not game.returning: break
	assert(initial_caught and absf(game.player.position.y-3.0)<.2 and game.hearts==4)
	game.lost = true
	game.start()
	print("PASS: first missed jump returns to the normal starting platform")
	# Save checkpoint three, then physically fall through each hazard category.
	for i in range(1,4): game.pad_landed(i*3,i,game.pads[i*3].position)
	var selected: Dictionary = {}
	for area in game.get_node("Course").find_children("*","Area3D"):
		for kind in ["lava","sweep","spikes","saw"]:
			if kind in area.name.to_lower() and not selected.has(kind): selected[kind] = area
	var kinds := ["lava","sweep","spikes","saw","missed landing"]
	for attempt in range(5):
		var before: int = game.hearts
		game.player.velocity = Vector3.ZERO
		game.player.collision_mask = 5
		if attempt < 4:
			var area: Area3D = selected[kinds[attempt]]
			game.player.position = area.global_position - Vector3(0,.1,0)
			game.last_surface_y = game.player.position.y
		else:
			game.player.position = game.spawn_point + Vector3(5,2,0)
			game.last_surface_y = game.spawn_point.y
		var caught := false
		var returned := false
		for tick in range(1000):
			await physics_frame
			if game.falling:
				assert(game.hearts == before-1,"A fall costs exactly one heart")
				game.begin_fall()
				assert(game.hearts == before-1,"Repeated overlap must not cost extra hearts")
			if game.returning: caught = true
			if game.lost:
				assert(attempt == 4 and game.hearts == 0)
				assert(game.player.position.y < .3,"Game over must occur on the base")
				returned = true
				break
			if caught and not game.returning and not game.falling:
				print("return landing pos=",game.player.position," spawn=",game.spawn_point," pad=",game.last_pad)
				assert(absf(game.player.position.y-game.spawn_point.y)<.3 and game.player.position.distance_to(game.spawn_point) < 2.8,"Bounce must land on the saved checkpoint")
				returned = true
				break
		assert(returned,"Fall/catch/return cycle did not complete: " + kinds[attempt])
		assert(game.hearts == 4-attempt)
		print("PASS: ",kinds[attempt]," -> mega base -> ","game over" if attempt==4 else "checkpoint", "; hearts=",game.hearts)
	assert(game.lost and not game.running)
	game.start()
	assert(game.hearts == 5 and game.checkpoint == 0 and not game.falling and not game.returning)
	assert(game.player.position.distance_to(Vector3(0,3.08,-10)) < .1)
	print("PASS: five hearts, five physical falls, catch/return, game over, fresh restart")
	for i in range(1,10): game.pad_landed(i*3,i,game.pads[i*3].position)
	game.player.position = Vector3(-game.spawn_point.x,game.spawn_point.y+2,-game.spawn_point.z)
	game.player.velocity = Vector3.ZERO
	game.begin_fall()
	var high_caught := false
	var high_returned := false
	for tick in range(1500):
		await physics_frame
		if game.returning: high_caught = true
		if high_caught and not game.returning and not game.falling:
			high_returned = true
			break
	assert(high_returned and absf(game.player.position.y-game.spawn_point.y)<.3)
	assert(game.checkpoint == 9 and game.hearts == 4)
	print("PASS: mega trampoline returns from the opposite side to checkpoint nine")
	game.queue_free()
	await process_frame
	quit()
