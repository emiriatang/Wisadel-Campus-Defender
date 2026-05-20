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

## 重置游戏数据
func reset() -> void:
	_score = 0
	_kill_count = 0
	_state = GameState.PLAYING
