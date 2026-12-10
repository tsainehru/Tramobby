extends AnimatableBody3D
@export var pad_index: int = 0
@export var checkpoint: int = 0
@export var bounce_power: float = 13.2
@export var drift: float = 0.0
var home: Vector3
var clock: float = 0.0
var squash: float = 0.0
@onready var visual: Node3D = $Visual
var resting_scale: Vector3
func _ready() -> void:
	home = position
	resting_scale = visual.scale
func _physics_process(delta: float) -> void:
	clock += delta
	if drift > 0: position.x = home.x + sin(clock * 0.8) * drift
	squash = move_toward(squash, 0.0, delta * 3.5)
	visual.scale = resting_scale * Vector3(1 + squash * 0.08, 1 - squash * 0.3, 1 + squash * 0.08)
func landed(player: CharacterBody3D) -> void:
	squash = 1.0
	var game = get_tree().get_first_node_in_group("game")
	if game == null: return
	if pad_index == 0:
		player.velocity.y = game.base_landed()
		return
	game.pad_landed(pad_index, checkpoint, global_position)
	if game.running: player.velocity.y = bounce_power + (2.0 if Input.is_physical_key_pressed(KEY_SPACE) else 0.0)
