## LevelManager - 关卡管理器
## 管理普通关卡与BOSS场景的切换逻辑。
## 检测玩家X坐标到达关卡终点时触发场景切换。
class_name LevelManager
extends Node2D

## 当前关卡总长度（像素）
@export var level_length: float = 5000.0

## BOSS场景路径
@export var boss_scene_path: String = "res://scene/levels/boss_arena.tscn"

## 过渡颜色
@export var transition_color: Color = Color.BLACK

## 过渡时长（秒）
@export var transition_duration: float = 0.8

var _player_ref: Player = null
var _boss_triggered: bool = false
var _transition_layer: CanvasLayer


func _ready() -> void:
	_transition_layer = CanvasLayer.new()
	_transition_layer.layer = 128  # 最上层
	add_child(_transition_layer)

	EventBus.scene_transition_request.connect(_on_scene_transition)


func _process(_delta: float) -> void:
	if _boss_triggered:
		return

	if not _player_ref:
		_find_player()
		return

	if _player_ref.global_position.x >= level_length:
		_trigger_boss_transition()


func _trigger_boss_transition() -> void:
	_boss_triggered = true
	GameManager.set_state(GameManager.GameState.TRANSITIONING)

	# 切换BGM到BOSS战
	AudioManager.play_bgm(AudioManager.BGMType.BOSS)

	# 淡出效果
	await _fade_out()
	# 切换到BOSS场景
	get_tree().change_scene_to_file(boss_scene_path)
	# 淡入
	await _fade_in()

	GameManager.set_state(GameManager.GameState.PLAYING)


func _fade_out() -> void:
	var color_rect: ColorRect = ColorRect.new()
	color_rect.color = transition_color
	color_rect.modulate.a = 0.0
	color_rect.size = get_viewport().get_visible_rect().size
	_transition_layer.add_child(color_rect)

	var tween: Tween = create_tween()
	tween.tween_property(color_rect, "modulate:a", 1.0, transition_duration)
	await tween.finished


func _fade_in() -> void:
	if _transition_layer.get_child_count() > 0:
		var color_rect: ColorRect = _transition_layer.get_child(0) as ColorRect
		if color_rect:
			var tween: Tween = create_tween()
			tween.tween_property(color_rect, "modulate:a", 0.0, transition_duration)
			await tween.finished
			color_rect.queue_free()


func _on_scene_transition(target_scene: String) -> void:
	_trigger_transition_to(target_scene)


func _trigger_transition_to(target: String) -> void:
	GameManager.set_state(GameManager.GameState.TRANSITIONING)
	await _fade_out()
	get_tree().change_scene_to_file(target)
	await _fade_in()
	GameManager.set_state(GameManager.GameState.PLAYING)


func _find_player() -> void:
	var tree: SceneTree = get_tree()
	if tree:
		var players: Array = tree.get_nodes_in_group("player")
		if players.size() > 0:
			_player_ref = players[0] as Player
