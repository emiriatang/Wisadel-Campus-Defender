## EnemyWaveSpawner - 敌人生成器
## 仅启用两种生成模式:
##   1. 屏幕右侧横向推进 — 敌人在相机右边缘地面高度生成，向左突进
##   2. 屏幕顶部高空掉落 — 敌人在相机上方随机X位置生成，自由落体
## 左侧、地面前方等所有其他生成点已关闭。
class_name EnemyWaveSpawner
extends Node2D

## 生成模式枚举
enum SpawnMode {
	RIGHT_FLANK,  ## 右侧横向推进
	TOP_DROP,     ## 顶部高空掉落
}

## 小怪场景
@export var enemy_scene: PackedScene

## 地面 Y 坐标
@export var ground_y: float = 300.0

# ========== 右侧推进参数 ==========
@export var right_spawn_interval_min: float = 3.0
@export var right_spawn_interval_max: float = 6.0
@export var right_spawn_count_min: int = 1
@export var right_spawn_count_max: int = 2
@export var right_spawn_speed: float = -120.0  ## 向左突进初始速度

# ========== 顶部掉落参数 ==========
@export var top_spawn_interval_min: float = 4.0
@export var top_spawn_interval_max: float = 8.0
@export var top_spawn_count_min: int = 1
@export var top_spawn_count_max: int = 2
@export var top_spawn_height: float = -200.0  ## 相机上方偏移（无绑定节点时的备选）
@export var top_spawn_node: Node2D = null     ## 绑定此节点后，从该节点位置生成

## 是否激活
@export var is_active: bool = true

var _right_timer: float = 0.0
var _top_timer: float = 0.0
var _camera: Camera2D
var _player_ref: Player


func _ready() -> void:
	_reset_right_timer()
	_reset_top_timer()


func _process(delta: float) -> void:
	if not is_active:
		return

	if not _camera:
		_find_camera()
		return
	if not _player_ref:
		_find_player()
		return

	# 右侧生成计时
	_right_timer -= delta
	if _right_timer <= 0.0:
		_spawn_right_flank()
		_reset_right_timer()

	# 顶部生成计时
	_top_timer -= delta
	if _top_timer <= 0.0:
		_spawn_top_drop()
		_reset_top_timer()


func _reset_right_timer() -> void:
	_right_timer = randf_range(right_spawn_interval_min, right_spawn_interval_max)


func _reset_top_timer() -> void:
	_top_timer = randf_range(top_spawn_interval_min, top_spawn_interval_max)


## 模式1：屏幕右侧横向推进
func _spawn_right_flank() -> void:
	if not enemy_scene:
		return

	var count: int = randi_range(right_spawn_count_min, right_spawn_count_max)
	var camera_right: float = _camera.get_screen_center_position().x + _camera.get_viewport().get_visible_rect().size.x * 0.6

	for _i in range(count):
		var enemy: EnemyBase = enemy_scene.instantiate() as EnemyBase
		if enemy == null:
			continue

		# 右侧地面位置，Y 略有随机偏移
		var spawn_y: float = ground_y + randf_range(-20.0, 40.0)
		enemy.global_position = Vector2(camera_right, spawn_y)

		get_tree().current_scene.add_child(enemy)

		# 向左推进
		enemy.velocity = Vector2(right_spawn_speed, 0.0)
		if enemy.has_method("set_spawn_mode"):
			enemy.set_spawn_mode(SpawnMode.RIGHT_FLANK)

		if _player_ref:
			enemy.set_target(_player_ref)

		await get_tree().create_timer(0.3).timeout


## 模式2：屏幕顶部高空掉落
func _spawn_top_drop() -> void:
	if not enemy_scene:
		return

	var count: int = randi_range(top_spawn_count_min, top_spawn_count_max)

	for _i in range(count):
		var enemy: EnemyBase = enemy_scene.instantiate() as EnemyBase
		if enemy == null:
			continue

		# 有绑定节点 → 从节点位置生成
		if top_spawn_node and is_instance_valid(top_spawn_node):
			var offset_x: float = randf_range(-20.0, 20.0)
			var offset_y: float = randf_range(-10.0, 10.0)
			enemy.global_position = top_spawn_node.global_position + Vector2(offset_x, offset_y)
		else:
			# 无绑定节点 → 相机上方随机X
			var cam_center: Vector2 = _camera.get_screen_center_position()
			var viewport_width: float = _camera.get_viewport().get_visible_rect().size.x * 0.5
			var spawn_x: float = cam_center.x + randf_range(-viewport_width * 0.8, viewport_width * 0.8)
			var spawn_y: float = cam_center.y + top_spawn_height
			enemy.global_position = Vector2(spawn_x, spawn_y)

		get_tree().current_scene.add_child(enemy)

		# 自由落体
		enemy.velocity = Vector2(randf_range(-30.0, 30.0), 200.0)
		if enemy.has_method("set_spawn_mode"):
			enemy.set_spawn_mode(SpawnMode.TOP_DROP)

		if _player_ref:
			enemy.set_target(_player_ref)

		await get_tree().create_timer(0.25).timeout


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
