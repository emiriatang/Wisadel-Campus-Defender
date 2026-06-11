## GameManager - 游戏状态管理器
## 管理游戏全局状态：分数、关卡进度、游戏阶段。
extends Node

enum GameState {
	PLAYING,
	PAUSED,
	GAME_OVER,
	VICTORY,
	TRANSITIONING,
}

var _state: GameState = GameState.PLAYING
var _score: int = 0
var _kill_count: int = 0
var skip_entry_dialogue: bool = false
var _boss_hp_multiplier: float = 1.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

## 当前游戏状态
func get_state() -> GameState:
	return _state

## 设置游戏状态
func set_state(new_state: GameState) -> void:
	_state = new_state
	match _state:
		GameState.PLAYING:
			get_tree().paused = false
		GameState.PAUSED:
			get_tree().paused = true

## 是否正在游戏中
func is_playing() -> bool:
	return _state == GameState.PLAYING

## 添加分数
func add_score(points: int) -> void:
	_score += points
	EventBus.score_changed.emit(_score)

## 获取分数
func get_score() -> int:
	return _score

## 添加击杀数
func add_kill() -> void:
	_kill_count += 1

## 获取击杀数
func get_kill_count() -> int:
	return _kill_count

## 获取Boss血量缩放倍率
func get_boss_hp_multiplier() -> float:
	return _boss_hp_multiplier

## 死亡一次，Boss血量缩减20%
func reduce_boss_hp() -> void:
	_boss_hp_multiplier *= 0.8

## 重置Boss血量缩放（返回主菜单时调用）
func reset_boss_hp_multiplier() -> void:
	_boss_hp_multiplier = 1.0

## 重置游戏数据
func reset() -> void:
	_score = 0
	_kill_count = 0
	_state = GameState.PLAYING
	skip_entry_dialogue = false
