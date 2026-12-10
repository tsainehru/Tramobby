extends CanvasLayer
signal chosen(index: int)
signal play_requested
const LEVELS = preload("res://scripts/levels.gd").LEVELS
var game: Node
var heading: Label
var description: Label
var play_button: Button
var cards: Array = []
func _ready() -> void:
	game = get_parent()
	layer = 30
	var canvas := Control.new()
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(.015,.04,.09,.14)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(shade)
	var brand: Label = game.text_label("TRAMOBBY / SKYWARD COLLECTION",28)
	brand.position = Vector2(44,32)
	canvas.add_child(brand)
	var counter: Label = game.text_label("5 LEVELS  /  50 CHECKPOINTS",28,Color("d2fff0"))
	counter.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	counter.offset_left = -410
	counter.offset_right = -42
	counter.offset_top = 32
	counter.offset_bottom = 80
	canvas.add_child(counter)
	var hero := PanelContainer.new()
	hero.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	hero.offset_left = 44
	hero.offset_right = 520
	hero.offset_top = -218
	hero.offset_bottom = 153
	hero.add_theme_stylebox_override("panel",game.box(Color("17334e")))
	canvas.add_child(hero)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",10)
	hero.add_child(column)
	column.add_child(game.text_label("TRAMOBBY",96))
	column.add_child(game.text_label("BOUNCE. FALL. BOUNCE BACK.",24,Color("8ff3d2")))
	heading = game.text_label("",32)
	column.add_child(heading)
	description = game.text_label("",24,Color("d3e8fa"))
	column.add_child(description)
	column.add_child(game.text_label("5 HEARTS / A GIANT SAFETY BOUNCE",24,Color("ffcf9f")))
	play_button = Button.new()
	play_button.custom_minimum_size.y = 60
	play_button.add_theme_font_override("font",game.PIXEL_FONT)
	play_button.add_theme_font_size_override("font_size",32)
	play_button.add_theme_color_override("font_color",Color("12304b"))
	play_button.add_theme_stylebox_override("normal",game.box(Color("4ee6ad")))
	play_button.add_theme_stylebox_override("hover",game.box(Color("8ff8cd")))
	play_button.add_theme_stylebox_override("pressed",game.box(Color("2acc89")))
	play_button.pressed.connect(func(): play_requested.emit())
	column.add_child(play_button)
	column.add_child(game.text_label("WASD MOVE  /  SPACE JUMP + BOOST",24,Color("b1d0e8")))
	var select_hint: Label = game.text_label("CHOOSE YOUR LEVEL",28)
	select_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	select_hint.offset_left = 44
	select_hint.offset_top = -188
	select_hint.offset_right = 700
	select_hint.offset_bottom = -157
	canvas.add_child(select_hint)
	var strip := PanelContainer.new()
	strip.anchor_top = 1
	strip.anchor_bottom = 1
	strip.anchor_right = 1
	strip.offset_left = 44
	strip.offset_right = -44
	strip.offset_top = -151
	strip.offset_bottom = -31
	strip.add_theme_stylebox_override("panel",game.box(Color("17334e")))
	canvas.add_child(strip)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	strip.add_child(row)
	for i in range(5):
		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_override("font",game.PIXEL_FONT)
		button.add_theme_font_size_override("font_size",28)
		button.add_theme_stylebox_override("hover",game.box(Color("74f0ba")))
		button.add_theme_stylebox_override("pressed",game.box(Color("4ed690")))
		button.pressed.connect(func(): chosen.emit(i))
		row.add_child(button)
		cards.append(button)
	refresh(0)
func refresh(index: int) -> void:
	if heading == null: return
	heading.text = "%02d / %s" % [index+1,LEVELS[index].name]
	description.text = LEVELS[index].description
	play_button.text = "PLAY LEVEL %02d" % (index+1)
	for i in range(cards.size()):
		var cleared: bool = game.completed_levels[i]
		var short_tag: String = "CLEARED" if cleared else LEVELS[i].tag.split(" / ")[0]
		cards[i].text = "%02d  %s\n%s" % [i+1,LEVELS[i].name,short_tag]
		cards[i].add_theme_stylebox_override("normal",game.box(Color("4ee6ad") if i==index else Color("17334e")))
		cards[i].add_theme_color_override("font_color",Color("153649") if i==index else Color.WHITE)
	play_button.grab_focus()

