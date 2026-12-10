extends SceneTree
const PAD_SCRIPT = preload("res://scripts/pad.gd")
const HAZARD_SCRIPT = preload("res://scripts/hazard.gd")
const PROFILES = preload("res://scripts/levels.gd").LEVELS
var level_id: int = 0
var profile: Dictionary
var course: Node3D
var palette := [Color("4389ff"), Color("ffe13c"), Color("ff5a70"), Color("4ee68b"), Color("ae7aff"), Color("30d9e2")]
func own(node: Node, parent: Node) -> Node:
	parent.add_child(node)
	node.owner = course
	return node
func model(asset: String, parent: Node) -> Node3D:
	var n: Node3D = load("res://assets/trampoline_open.tscn" if asset == "trampoline" else "res://assets/models/" + asset + ".glb").instantiate()
	own(n, parent)
	n.scene_file_path = ""
	for child in n.find_children("*"):
		child.owner = course
	return n
func tint(n: Node3D, color: Color, only_cap: bool = false) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	for child in n.find_children("*", "MeshInstance3D"):
		if not only_cap or "platform" in child.name.to_lower(): child.material_override = material
func label(text: String, pos: Vector3, parent: Node, size: int = 48) -> void:
	var n := Label3D.new()
	n.text = text
	n.position = pos
	n.font = load("res://assets/ui/monogram.ttf")
	n.font_size = size
	n.pixel_size = 0.012
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.modulate = Color.WHITE
	n.outline_modulate = Color("18334e")
	n.outline_size = 10
	own(n, parent)
func pad(index: int, pos: Vector3, width: float, cp: int) -> Node3D:
	var n := AnimatableBody3D.new()
	n.name = "MegaTrampoline" if index == 0 else "Trampoline%02d" % index
	n.set_script(PAD_SCRIPT)
	n.pad_index = index
	n.checkpoint = cp
	n.bounce_power = 20.0 if index == 0 else 13.2
	if index in [13,14,25]: n.drift = profile.drift
	if level_id == 2 and index > 0 and cp == 0: n.drift = profile.drift
	if level_id == 4 and index % 5 in [1,2] and cp == 0: n.drift = profile.drift
	n.position = pos
	if index == 0: n.collision_layer = 4
	own(n,course)
	var v := model("trampoline", n)
	v.name = "Visual"
	var sy := 2.0 if index == 0 else 0.8
	v.scale = Vector3(width / 2.5, sy, width / 2.5)
	v.position.y = -0.84 * sy
	var deck := model("platform",n)
	deck.position.y = -0.84 * sy - 0.36
	deck.scale = Vector3(width * 1.32, 1.7, width * 1.32)
	tint(deck, Color("43ef82") if index == 0 else palette[(index - 1) % palette.size()])
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = width / 2.0
	shape.height = 0.3
	collision.shape = shape
	collision.position.y = -0.15
	own(collision,n)
	if cp > 0:
		n.add_to_group("checkpoints", true)
		var flag := model("flag", n)
		flag.position = Vector3(-width * 0.30, 0, -0.5)
		flag.scale = Vector3.ONE * 2.1
		label("CHECKPOINT %02d" % cp, Vector3(0, 2.6, 0), n, 34)
	if index == 0:
		label("MEGA TRAMPOLINE", Vector3(0, 1.2, -16), n, 70)
		var arrow := model("arrow",n)
		arrow.position = Vector3(0,0.15,-8)
		arrow.scale = Vector3.ONE * 5
	return n
func lava_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load("res://assets/lava.png")
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE * 0.15
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.emission_enabled = false
	mat.emission_texture = mat.albedo_texture
	mat.emission = Color("ff762b")
	mat.emission_energy_multiplier = 0.6
	return mat
func hazard(parent: Node, pos: Vector3, kind: String) -> Area3D:
	var area := Area3D.new()
	area.name = kind.capitalize()
	area.set_script(HAZARD_SCRIPT)
	area.position = pos
	area.collision_layer = 0
	area.collision_mask = 2
	own(area,parent)
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	var mesh: Node3D
	match kind:
		"lava":
			mesh = model("platform",area)
			mesh.scale = Vector3(0.6,0.25,2.4)
			box.size = Vector3(0.6,0.3,2.4)
		"saw":
			mesh = model("saw",area)
			mesh.scale = Vector3.ONE * 1.2
			box.size = Vector3(.85,.85,.3)
			area.spin = 1.5
			area.wobble = 0.35
		"spikes":
			mesh = model("trap-spikes",area)
			mesh.scale = Vector3.ONE * 1.7
			box.size = Vector3(1.0,.65,1.0)
		_:
			mesh = model("pipe",area)
			mesh.rotation.z = PI / 2
			mesh.scale = Vector3(.24,2.5,.24)
			mesh.position.x = .7
			box.size = Vector3(1.8,.28,.3)
			area.spin = .8
	if kind == "lava" or kind == "sweep":
		for child in mesh.find_children("*","MeshInstance3D"): child.material_override = lava_material()
	collider.shape = box
	own(collider,area)
	return area
func _initialize() -> void:
	build.call_deferred()
func build() -> void:
	for index in range(5):
		level_id = index
		profile = PROFILES[index]
		palette = profile.palette
		build_one()
	quit()
func build_one() -> void:
	course = Node3D.new()
	course.name = "Course"
	pad(0,Vector3.ZERO,42,0)
	var start := StaticBody3D.new()
	start.name = "StartPlatform"
	start.position = Vector3(0,3,-10)
	own(start,course)
	var start_model := model("platform-fortified",start)
	start_model.scale = Vector3(7,2,7)
	start_model.position.y = -.41
	tint(start_model,Color("4be784"))
	var start_shape := CollisionShape3D.new()
	var start_box := BoxShape3D.new()
	start_box.size = Vector3(7,.4,7)
	start_shape.shape = start_box
	start_shape.position.y = -.2
	own(start_shape,start)
	var start_arrow := model("arrow",start)
	start_arrow.scale = Vector3.ONE * 2
	start_arrow.rotation.y = PI / 2
	start_arrow.position = Vector3(-2,.05,-1)
	label("START  /  SPACE TO JUMP",Vector3(0,2,0),start,28)
	for i in range(1,31):
		var cp: int = i / 3 if i % 3 == 0 else 0
		var angle: float = -PI / 2 + float(i - 1) * float(profile.turn)
		var radius: float = profile.radius + profile.wave * sin(float(i-1)*.5)
		var pos := Vector3(cos(angle)*radius,4.8+float(i-1)*float(profile.rise),sin(angle)*radius)
		var width: float = 5.4 if cp > 0 else (3.6 if level_id==0 and i in [22,23] else profile.width)
		var n := pad(i,pos,width,cp)
		if cp == 0:
			if i in [4,5,16,17,28,29]: hazard(n,Vector3(1.35,.18,0),"lava")
			if i in [7,8,19,20]: hazard(n,Vector3(1.7,.8,0),"sweep")
			if i in [10,11]: hazard(n,Vector3(1.35,.1,0),"spikes")
			if i in [25,26]: hazard(n,Vector3(1.8,1,0),"saw")
		if cp == 0 and level_id > 0:
			match level_id:
				1:
					if i % 2 == 0: hazard(n,Vector3(-1.4,.18,0),"lava")
				2:
					if i % 4 == 0: hazard(n,Vector3(-1.8,1,0),"saw")
				3:
					if i % 4 == 1: hazard(n,Vector3(-1.35,.1,0),"spikes")
					if i % 4 == 2: hazard(n,Vector3(-1.8,.8,0),"sweep")
				4:
					if i % 4 == 1: hazard(n,Vector3(-1.45,.18,0),"lava")
					if i % 4 == 2: hazard(n,Vector3(-1.8,1,0),"saw")
		if level_id > 0:
			var radial := Vector3(pos.x,0,pos.z).normalized()
			for obstacle in n.get_children():
				if obstacle is Area3D:
					var side := -1.0 if obstacle.position.x < 0 else 1.0
					var height: float = obstacle.position.y
					obstacle.position = radial * side * maxf(absf(obstacle.position.x),1.75)
					obstacle.position.y = height
					obstacle.rotation.y = atan2(-radial.z*side,radial.x*side)
		if i == 30:
			var star := model("star",n)
			star.position = Vector3(0,1,-.4)
			star.scale = Vector3.ONE * 5
			label("YOU MADE IT!",Vector3(0,5,0),n,64)
	# Lava is a downloaded platform mesh with a downloaded CC0 lava texture.
	var ocean := hazard(course,Vector3(0,-4,0),"lava")
	var ocean_model: Node3D = ocean.get_child(0)
	ocean_model.scale = Vector3(85,1,85)
	var ocean_shape: CollisionShape3D = ocean.get_child(1)
	ocean_shape.shape = ocean_shape.shape.duplicate()
	ocean_shape.shape.size = Vector3(85,.7,85)
	# Downloaded cloud models surround the route without blocking landings.
	var rng := RandomNumberGenerator.new()
	rng.seed = 27 + level_id*91
	for i in range(54):
		var cloud := model("cloud",course)
		var angle := rng.randf_range(0,TAU)
		var radius := rng.randf_range(32,54)
		cloud.position = Vector3(cos(angle)*radius,rng.randf_range(-2,66),sin(angle)*radius)
		cloud.scale = Vector3.ONE * rng.randf_range(3,6)
		cloud.rotation.y = rng.randf_range(0,TAU)
		tint(cloud, profile.cloud)
	for child in course.find_children("*","Label3D"):
		child.no_depth_test = false
	var packed := PackedScene.new()
	var status := packed.pack(course)
	if status == OK: status = ResourceSaver.save(packed,profile.scene)
	print("Saved level ",level_id+1,": ",profile.name," status=",status)
	course.free()


