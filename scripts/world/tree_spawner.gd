## TreeSpawner - 树木生成器
## 在道路两侧随机生成树木。树木作为装饰和小怪生成载体。
class_name TreeSpawner
extends Node2D

## 树木场景
@export var tree_scene: PackedScene

## 地面Y坐标（树木底部对齐位置）
@export var ground_y: float = 300.0

## 道路宽度（X轴中心到边缘的距离，无树区域）
@export var road_width: float = 150.0

## 树间距范围
@export var spacing_min: float = 200.0
@export var spacing_max: float = 400.0

## 是否激活生成
@export var is_active: bool = true

## 生成区域前方的相机偏移
@export var spawn_ahead_distance: float = 800.0
@export var despawn_behind_distance: float = 600.0

## 小怪场景（传给树木的生成器）
@export var enemy_scene: PackedScene

var _next_spawn_x: float = 0.0
var _camera: Camera2D
var _spawned_trees: Array[Node2D] = []
var _player_ref: Player = null


func _ready() -> void:
	_next_spawn_x = 200.0


func _process(_delta: float) -> void:
	if not is_active:
		return

	if not _camera:
		_find_camera()
		return
	if not _player_ref:
		_find_player()
		return

	var camera_right: float = _camera.get_screen_center_position().x + spawn_ahead_distance

	# 在相机前方生成树木
	while _next_spawn_x < camera_right:
		_spawn_tree_pair(_next_spawn_x)
		_next_spawn_x += randf_range(spacing_min, spacing_max)

	# 清理后方树木
	_cleanup_trees()


func _spawn_tree_pair(x: float) -> void:
	if not tree_scene:
		return

	# 随机决定哪侧有树（或两侧）
	var spawn_top: bool = randf() > 0.3
	var spawn_bottom: bool = randf() > 0.3

	if spawn_top:
		var offset_y: float = -randf_range(120.0, 250.0)
		_spawn_single_tree(x, ground_y + offset_y)

	if spawn_bottom:
		var offset_y: float = randf_range(120.0, 250.0)
		_spawn_single_tree(x, ground_y + offset_y)


func _spawn_single_tree(x: float, y: float) -> void:
	var tree: Node2D = tree_scene.instantiate()
	tree.global_position = Vector2(x, y)
	add_child(tree)
	_spawned_trees.append(tree)

	# 配置树上的敌人生成器
	var spawner: EnemySpawner = tree.get_node_or_null("EnemySpawner") as EnemySpawner
	if spawner and enemy_scene:
		spawner.enemy_scene = enemy_scene
		if _player_ref:
			spawner.set_player(_player_ref)


func _cleanup_trees() -> void:
	if not _camera:
		return

	var camera_left: float = _camera.get_screen_center_position().x - despawn_behind_distance
	var to_remove: Array[Node2D] = []

	for tree in _spawned_trees:
		if not is_instance_valid(tree):
			to_remove.append(tree)
		elif tree.global_position.x < camera_left:
			to_remove.append(tree)

	for tree in to_remove:
		_spawned_trees.erase(tree)
		if is_instance_valid(tree):
			tree.queue_free()


func _find_camera() -> void:
	var tree: SceneTree = get_tree()
	if tree:
		var cameras: Array = tree.get_nodes_in_group("game_camera")
		if cameras.size() > 0:
			_camera = cameras[0] as Camera2D


func _find_player() -> void:
	var tree: SceneTree = get_tree()
	if tree:
		var players: Array = tree.get_nodes_in_group("player")
		if players.size() > 0:
			_player_ref = players[0] as Player
