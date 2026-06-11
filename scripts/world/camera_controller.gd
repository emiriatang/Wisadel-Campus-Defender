class_name CameraController
extends Node2D

@export var follow_speed: float = 5.0
@export var left_limit: float = 0.0
@export var right_limit: float = 5000.0

@onready var _camera: Camera2D = $Camera2D

var _player: Player
var _viewport_width: float = 1152.0


func _ready() -> void:
	_camera.add_to_group("game_camera")
	_camera.make_current()
	_find_player()
	_viewport_width = get_viewport_rect().size.x
	global_position = Vector2(_viewport_width * 0.5, 0.0)


func _process(delta: float) -> void:
	if not _player:
		_find_player()
		return

	_viewport_width = get_viewport_rect().size.x
	var half: float = _viewport_width * 0.5

	var target_x: float = max(half, _player.global_position.x)
	target_x = min(target_x, right_limit - half)
	target_x = max(target_x, left_limit + half)

	global_position.x = lerp(global_position.x, target_x, delta * follow_speed)
	global_position.y = lerp(global_position.y, _player.global_position.y, delta * follow_speed)


func _find_player() -> void:
	var players: Array = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		_player = players[0] as Player
