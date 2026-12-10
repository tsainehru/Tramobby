extends Node3D
const LEVELS = preload("res://scripts/levels.gd").LEVELS
var current_level: int = 0
var completed_levels := [false,false,false,false,false]
var home: CanvasLayer
var hud_layer: CanvasLayer
var home_clock: float = 0.0
const TITLES := ["Warm-up", "Hot edges", "Slow sweeps", "Spike sides", "Drifting pads", "Lava lane", "Around the beams", "Small landings", "Saw pass", "The final climb"]
var running: bool = false
var won: bool = false
var lost: bool = false
var hearts: int = 5
var falling: bool = false
var returning: bool = false
var last_surface_y: float = 3.0
var heart_views: Array = []
const HEART_FULL = preload("res://assets/ui/heart_full.png")
const HEART_EMPTY = preload("res://assets/ui/heart_empty.png")
const PIXEL_FONT = preload("res://assets/ui/monogram.ttf")
var checkpoint: int = 0
var last_pad: int = 0
var falls: int = 0
var elapsed: float = 0.0
var spawn_point := Vector3(0,3.08,-10)
var toast_clock: float = 0.0
var pads: Dictionary = {}
var hud: Label
var title_label: Label
var progress: ProgressBar
var toast: Label
var menu: PanelContainer
var menu_title: Label
var menu_body: Label
var play_button: Button
var guide: Node3D
var _qa: bool = false
@onready var player = $Player
func _ready() -> void:
	PIXEL_FONT.set("antialiasing", 0)
	for n in $Course.get_children():
		if n is AnimatableBody3D: pads[n.pad_index] = n
	make_ui()
	guide = preload("res://assets/models/star.glb").instantiate()
	guide.scale = Vector3.ONE * 2.4
	add_child(guide)
	home = preload("res://scripts/home.gd").new()
	home.chosen.connect(select_level)
	home.play_requested.connect(start)
	add_child(home)
	menu.hide()
	hud_layer.hide()
	apply_environment()
	player.camera.global_position = Vector3(0,6.5,13)
	player.camera.look_at(Vector3(0,8,-30))
	for arg in OS.get_cmdline_user_args():
		if arg == "--autoplay": start()
		if arg == "--qa": _qa = true
		if arg == "--capture": capture.call_deferred()
	if _qa: start()
func box(color: Color, _radius: int = 14) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	var green := color.g > color.b and color.g > color.r
	style.texture = preload("res://assets/ui/button.png") if green else preload("res://assets/ui/panel.png")
	for edge in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: style.set_texture_margin(edge,4)
	style.modulate_color = Color.WHITE if green else Color(.4,.56,.72,1)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style
func text_label(text: String, font_size: int, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font",PIXEL_FONT)
	l.add_theme_font_size_override("font_size",maxi(font_size,24))
	l.add_theme_color_override("font_color",color)
	return l
func make_ui() -> void:
	var layer := CanvasLayer.new()
	hud_layer = layer
	add_child(layer)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+edge,24)
	margin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(margin)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)
	var top := HBoxContainer.new()
	column.add_child(top)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel",box(Color("17334eea")))
	top.add_child(badge)
	var stack := VBoxContainer.new()
	badge.add_child(stack)
	stack.add_child(text_label("TRAMOBBY",40))
	title_label = text_label("WARM-UP  /  THE SKY IS THE LIMIT",13,Color("9de9ef"))
	stack.add_child(title_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	var health_panel := PanelContainer.new()
	health_panel.add_theme_stylebox_override("panel",box(Color("17334e")))
	top.add_child(health_panel)
	var health_column := VBoxContainer.new()
	health_panel.add_child(health_column)
	health_column.add_child(text_label("HEARTS",20))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",6)
	health_column.add_child(row)
	for i in range(5):
		var icon := TextureRect.new()
		icon.texture = HEART_FULL
		icon.custom_minimum_size = Vector2(36,36)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)
		heart_views.append(icon)
	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer2)
	var stats := PanelContainer.new()
	stats.add_theme_stylebox_override("panel",box(Color("17334eea")))
	top.add_child(stats)
	var stats_column := VBoxContainer.new()
	stats.add_child(stats_column)
	hud = text_label("CHECKPOINT  00 / 10     0:00     0 FALLS",18)
	stats_column.add_child(hud)
	progress = ProgressBar.new()
	progress.custom_minimum_size = Vector2(320,8)
	progress.max_value = 10
	progress.show_percentage = false
	progress.add_theme_stylebox_override("background",box(Color("284965"),4))
	progress.add_theme_stylebox_override("fill",box(Color("4ce9aa"),4))
	stats_column.add_child(progress)
	toast = text_label("",22)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(toast)
	var middle := Control.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(middle)
	var controls := text_label("WASD / arrows  move     SPACE  jump / boost     RIGHT-DRAG  look     R  retry     ESC  pause",15,Color("f4fbff"))
	controls.add_theme_color_override("font_shadow_color",Color("17334e"))
	controls.add_theme_constant_override("shadow_offset_x",1)
	controls.add_theme_constant_override("shadow_offset_y",1)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(controls)
	menu = PanelContainer.new()
	menu.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu.offset_left = -250
	menu.offset_top = -170
	menu.offset_right = 250
	menu.offset_bottom = 170
	menu.add_theme_stylebox_override("panel",box(Color("123049f5"),22))
	layer.add_child(menu)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",15)
	menu.add_child(content)
	menu_title = text_label("ONE WAY UP.",48)
	content.add_child(menu_title)
	menu_body = text_label("5 hearts. 10 checkpoints.\nJump from the start platform.\nCircle upward through the trampolines.\n\nA fall costs one heart. The mega\ntrampoline catches you down below.",19,Color("c9e5f6"))
	content.add_child(menu_body)
	play_button = Button.new()
	play_button.text = "LET'S BOUNCE"
	play_button.custom_minimum_size.y = 52
	play_button.add_theme_font_override("font",PIXEL_FONT)
	play_button.add_theme_font_size_override("font_size",20)
	play_button.add_theme_color_override("font_color",Color("123049"))
	play_button.add_theme_stylebox_override("normal",box(Color("52efb1"),10))
	play_button.add_theme_stylebox_override("hover",box(Color("9affe0"),10))
	play_button.add_theme_stylebox_override("pressed",box(Color("2ad99a"),10))
	play_button.pressed.connect(primary_action)
	content.add_child(play_button)
	var choose := Button.new()
	choose.text = "LEVEL SELECT"
	choose.custom_minimum_size.y = 40
	choose.add_theme_font_override("font",PIXEL_FONT)
	choose.add_theme_font_size_override("font_size",24)
	choose.pressed.connect(open_home)
	content.add_child(choose)
func primary_action() -> void:
	if won and current_level < 4:
		select_level(current_level+1)
	start()
func select_level(index: int) -> void:
	if index < 0 or index >= LEVELS.size(): return
	running = false
	player.enabled = false
	var old := get_node("Course")
	remove_child(old)
	old.queue_free()
	var course: Node3D = load(LEVELS[index].scene).instantiate()
	course.name = "Course"
	add_child(course)
	current_level = index
	pads.clear()
	for n in course.get_children():
		if n is AnimatableBody3D: pads[n.pad_index] = n
	hearts = 5
	falling = false
	returning = false
	checkpoint = 0
	last_pad = 0
	falls = 0
	elapsed = 0
	last_surface_y = 3.0
	spawn_point = Vector3(0,3.08,-10)
	player.position = spawn_point
	player.velocity = Vector3.ZERO
	player.collision_mask = 5
	player.yaw = 0
	player.yaw_goal = 0
	player.respawn_lock = 0
	player.autopilot = false
	won = false
	lost = false
	toast.text = ""
	toast_clock = 0
	apply_environment()
	home.refresh(index)
func open_home() -> void:
	select_level(current_level)
	menu.hide()
	hud_layer.hide()
	home.show()
func apply_environment() -> void:
	var environment: Environment = $WorldEnvironment.environment
	var sky: ProceduralSkyMaterial = environment.sky.sky_material
	match current_level:
		1:
			sky.sky_top_color = Color("ef976d")
			sky.sky_horizon_color = Color("f8d6a7")
			environment.fog_light_color = Color("edb597")
		4:
			sky.sky_top_color = Color("151632")
			sky.sky_horizon_color = Color("444479")
			environment.fog_light_color = Color("303658")
		_:
			sky.sky_top_color = Color("47aef0") if current_level != 3 else Color("718acf")
			sky.sky_horizon_color = Color("97d6fa")
			environment.fog_light_color = Color("99d4f7")
	sky.ground_horizon_color = sky.sky_horizon_color
	sky.ground_bottom_color = sky.sky_top_color
	environment.ambient_light_energy = .65 if current_level != 4 else .85
func start() -> void:
	if won or lost:
		hearts = 5
		falling = false
		returning = false
		last_surface_y = 3
		player.collision_mask = 5
		player.yaw = 0
		player.yaw_goal = 0
		checkpoint = 0
		last_pad = 0
		falls = 0
		elapsed = 0
		spawn_point = Vector3(0,3.08,-10)
		player.global_position = spawn_point
		player.velocity = Vector3.ZERO
		won = false
		lost = false
	running = true
	player.enabled = true
	menu.hide()
	if home != null: home.hide()
	if hud_layer != null: hud_layer.show()
func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo: return
	if home != null and home.visible:
		if event.keycode in [KEY_ENTER,KEY_SPACE]: start()
		return
	if event.keycode == KEY_R and running: respawn(false)
	if event.keycode == KEY_ESCAPE and not won and not lost:
		running = not running
		player.enabled = running
		menu.visible = not running
		menu_title.text = "TAKE A BREATHER."
		menu_body.text = "Your checkpoint is safe.\n\nReady to keep climbing?"
		play_button.text = "KEEP BOUNCING"
func pad_landed(index: int, cp: int, pos: Vector3) -> void:
	if not running or falling: return
	if returning:
		if index != checkpoint * 3: return
		returning = false
		player.collision_mask = 5
	last_surface_y = pos.y
	last_pad = maxi(index,last_pad)
	var next := mini(last_pad+1,30)
	var heading: Vector3 = pads[next].position - pos
	if heading.length() > .1: player.yaw_goal = atan2(-heading.x,-heading.z)
	if cp == checkpoint + 1:
		checkpoint = cp
		spawn_point = pos + Vector3(0,.08,0)
		toast.text = "CHECKPOINT %02d SAVED!" % cp
		toast_clock = 2.5
		if cp == 10:
			finish()
func respawn(_count_fall: bool = true) -> void:
	begin_fall()
func begin_fall() -> void:
	if not running or falling or returning: return
	falling = true
	falls += 1
	hearts = maxi(hearts-1,0)
	last_pad = checkpoint * 3
	player.collision_mask = 4
	if player.velocity.y > 0: player.velocity.y = 0
	toast.text = "-1 HEART  /  THE MEGA TRAMPOLINE WILL CATCH YOU"
	toast_clock = 3.0
func base_landed() -> float:
	if not running: return 0
	if hearts <= 0:
		falling = false
		game_over()
		return 0
	falling = false
	returning = true
	last_pad = checkpoint * 3
	player.collision_mask = 4
	toast.text = "BOUNCING BACK TO CHECKPOINT %02d" % checkpoint if checkpoint > 0 else "BACK TO THE START PLATFORM"
	toast_clock = 3.0
	var distance := Vector2(player.position.x-spawn_point.x,player.position.z-spawn_point.z).length()
	var travel_time := distance / 14.4 + .7
	var travel_boost := (spawn_point.y + 12.0 * travel_time * travel_time) / travel_time
	return maxf(maxf(20.0,sqrt(48.0*(spawn_point.y+4.0))),travel_boost)
func game_over() -> void:
	running = false
	lost = true
	player.enabled = false
	player.velocity = Vector3.ZERO
	menu_title.text = "OUT OF HEARTS!"
	menu_body.text = "Five falls. One more try?\n\nYou reached checkpoint %02d / 10.\nStart a fresh climb with five hearts." % checkpoint
	play_button.text = "TRY AGAIN"
	menu.show()
func finish() -> void:
	completed_levels[current_level] = true
	home.refresh(current_level)
	running = false
	won = true
	player.enabled = false
	player.velocity = Vector3.ZERO
	menu_title.text = "LEVEL COMPLETE!" if current_level < 4 else "TRAMOBBY COMPLETE!"
	menu_body.text = "All 10 checkpoints cleared.\n\nTime: %d:%02d    Falls: %d\nYou bounced your way to the sky." % [int(elapsed)/60,int(elapsed)%60,falls]
	play_button.text = "NEXT LEVEL" if current_level < 4 else "PLAY AGAIN"
	menu.show()
func _process(delta: float) -> void:
	for i in range(heart_views.size()): heart_views[i].texture = HEART_FULL if i < hearts else HEART_EMPTY
	if running: elapsed += delta
	hud.text = "CHECKPOINT  %02d / 10     %d:%02d     %d FALLS" % [checkpoint,int(elapsed)/60,int(elapsed)%60,falls]
	progress.value = checkpoint
	title_label.text = "%02d %s / %dm" % [current_level+1,LEVELS[current_level].name,int(maxf(player.position.y,0))]
	if toast_clock > 0:
		toast_clock -= delta
		toast.modulate.a = minf(toast_clock,1)
	else: toast.text = ""
	var next: int = mini(last_pad+1,30)
	if pads.has(next):
		guide.global_position = pads[next].global_position + Vector3(0,2.2 + sin(Time.get_ticks_msec()*.003)*.2,0)
		guide.rotation.y += delta
	if home != null and home.visible:
		home_clock += delta * .035
		var orbit := .75 + home_clock
		player.camera.position = Vector3(cos(orbit)*67,42,sin(orbit)*67)
		player.camera.look_at(Vector3(-5,22,0))
	if _qa and running:
		player.autopilot = true
		player.autopilot_target = pads[next].global_position
func capture() -> void:
	for i in range(8): await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var args := OS.get_cmdline_user_args()
	var index := args.find("--capture")
	if index >= 0 and index + 1 < args.size():
		get_viewport().get_texture().get_image().save_png(args[index+1])
	get_tree().quit()

