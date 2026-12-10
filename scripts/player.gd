extends CharacterBody3D
const SPEED: float = 7.8
const GRAVITY: float = 24.0
var yaw: float = 0.0
var yaw_goal: float = 0.0
var manual_look: float = 0.0
var pitch: float = 0.42
var enabled: bool = false
var autopilot: bool = false
var autopilot_target := Vector3.ZERO
var respawn_lock: float = 0.0
var animation: AnimationPlayer
var current_anim: String = ""
@onready var rig: Node3D = $Avatar
@onready var camera: Camera3D = $Camera3D
func _ready() -> void:
	add_to_group("player")
	var candidates := rig.find_children("*", "AnimationPlayer")
	if candidates.size() > 0: animation = candidates[0]
	animate("idle")
func _unhandled_input(event: InputEvent) -> void:
	if not enabled: return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		manual_look = 2.5
		yaw -= event.relative.x * 0.004
		pitch = clampf(pitch + event.relative.y * 0.003, 0.15, 0.85)
func _physics_process(delta: float) -> void:
	if not enabled: return
	if respawn_lock > 0:
		respawn_lock -= delta
		velocity = Vector3.ZERO
		return
	var game = get_tree().get_first_node_in_group("game")
	if is_on_floor() and not game.falling and not game.returning and (Input.is_action_just_pressed("ui_accept") or autopilot): velocity.y = 11.5
	var direction := Vector3.ZERO
	if game.returning:
		direction = game.spawn_point - global_position
		direction.y = 0
		if direction.length() < .15: direction = Vector3.ZERO
		else: direction = direction.normalized() * minf(1.0,direction.length()*1.7)
		if velocity.y < 0 and global_position.y < game.spawn_point.y + 2: collision_mask = 5
	elif autopilot:
		direction = autopilot_target - global_position
		direction.y = 0
		if direction.length() < 0.13: direction = Vector3.ZERO
		else: direction = direction.normalized() * minf(1.0, direction.length() * 1.8)
	else:
		var x := float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		var z := float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
		direction = Basis(Vector3.UP, yaw) * Vector3(x, 0, z).limit_length()
	var travel_speed := 14.4 if game.returning else SPEED
	velocity.x = move_toward(velocity.x, direction.x * travel_speed, delta * 35)
	velocity.z = move_toward(velocity.z, direction.z * travel_speed, delta * 35)
	velocity.y = maxf(velocity.y - GRAVITY * delta, -45)
	move_and_slide()
	if direction.length() > 0.05: rig.rotation.y = lerp_angle(rig.rotation.y, atan2(direction.x, direction.z), delta * 12)
	if is_on_floor():
		for i in range(get_slide_collision_count()):
			var contact := get_slide_collision(i)
			if contact.get_normal().y > 0.7 and contact.get_collider().has_method("landed"):
				contact.get_collider().landed(self)
				if not enabled:
					animate("die" if game.lost else "emote-yes")
					return
				break
	animate("idle" if is_on_floor() and velocity.y <= 0 else ("jump" if velocity.y > 0 else "fall"))
	if not game.falling and not game.returning and global_position.y < game.last_surface_y - 1.2:
		game.begin_fall()
	if game.falling:
		var horizontal := Vector2(global_position.x,global_position.z)
		if horizontal.length() > 19:
			horizontal = horizontal.normalized() * 19
			global_position.x = horizontal.x
			global_position.z = horizontal.y
			velocity.x = 0
			velocity.z = 0
	if is_on_floor() and game.returning:
		for i in range(get_slide_collision_count()):
			if get_slide_collision(i).get_collider().name == "StartPlatform":
				game.returning = false
				game.last_surface_y = 3.0
				collision_mask = 5
func _process(delta: float) -> void:
	var game = get_tree().get_first_node_in_group("game")
	if game == null: return
	manual_look = maxf(manual_look-delta,0)
	if game.running:
		if manual_look <= 0: yaw = lerp_angle(yaw,yaw_goal,minf(delta*2.5,1))
		var look := global_position + Basis(Vector3.UP, yaw) * Vector3(0, 2.6, -5)
		var offset := Vector3(sin(yaw) * 10.5, 3.3 + pitch * 2, cos(yaw) * 10.5)
		camera.global_position = camera.global_position.lerp(global_position + offset, minf(delta * 9, 1))
		camera.look_at(look)
func animate(which: String) -> void:
	if animation == null or which == current_anim: return
	if animation.has_animation(which):
		animation.play(which, 0.15)
		current_anim = which
