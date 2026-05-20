## EnemySpawner - 敌人生成器
## 挂在树木节点上，随机触发小怪掉落。频率和数量可配置。
class_name EnemySpawner
extends Node2D

## 小怪场景
@export var enemy_scene: PackedScene

## 生成间隔范围（秒）
@export var spawn_interval_min: float = 2.0
@export var spawn_interval_max: float = 5.0

## 每次生成数量范围
@export var spawn_count_min: int = 1
@export var spawn_count_max: int = 3

## 是否激活
@export var is_active: bool = true

## 生成的敌人引用
var _spawned_enemies: Array[EnemyBase] = []

var _spawn_timer: float = 0.0
var _player_ref: Player = null


func _ready() -> void:
	_reset_timer()


func _process(delta: float) -> void:
	if not is_active:
		return

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_enemies()
		_reset_timer()

	# 清理已死亡的敌人引用
	_spawned_enemies = _spawned_enemies.filter(func(e): return is_instance_valid(e) and not e.is_dead())


func _reset_timer() -> void:
	_spawn_timer = randf_range(spawn_interval_min, spawn_interval_max)


func _spawn_enemies() -> void:
	if not enemy_scene:
		return

	var count: int = randi_range(spawn_count_min, spawn_count_max)

	for _i in range(count):
		var enemy: EnemyBase = enemy_scene.instantiate() as EnemyBase
		if enemy == null:
			continue

		# 随机生成位置（树的不同分支）
		var offset_x: float = randf_range(-20.0, 20.0)
		var offset_y: float = randf_range(-40.0, 0.0)
		enemy.global_position = global_position + Vector2(offset_x, offset_y)

		get_tree().current_scene.add_child(enemy)

		# 设置目标
		if not _player_ref:
			_find_player()
		if _player_ref:
			enemy.set_target(_player_ref)

		_spawned_enemies.append(enemy)

		# 短暂延迟防止重叠
		await get_tree().create_timer(0.2).timeout


func _find_player() -> void:
	var tree: SceneTree = get_tree()
	if tree:
		var players: Array = tree.get_nodes_in_group("player")
		if players.size() > 0:
			_player_ref = players[0] as Player


## 设置玩家引用
func set_player(player: Player) -> void:
	_player_ref = player

	# 设置已有敌人的目标
	for enemy in _spawned_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead():
			enemy.set_target(player)
