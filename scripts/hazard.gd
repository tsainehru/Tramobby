extends Area3D
@export var spin: float = 0.0
@export var wobble: float = 0.0
var clock: float = 0.0
var home: Vector3
func _ready() -> void:
	home = position
	body_entered.connect(_on_body)
func _physics_process(delta: float) -> void:
	clock += delta
	rotation.y += spin * delta
	if wobble > 0: position.x = home.x + sin(clock) * wobble
func _on_body(body: Node3D) -> void:
	if body.is_in_group("player"):
		var game = get_tree().get_first_node_in_group("game")
		if game != null and game.running: game.respawn(true)
