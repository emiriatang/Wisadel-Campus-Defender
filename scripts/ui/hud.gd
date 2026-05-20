## HUD - 游戏主界面
## 显示玩家血量、BOSS血量、击杀数、分数和攻击模式指示器。
class_name HUD
extends CanvasLayer

# ========== 节点引用 ==========
@onready var _player_health_bar: ProgressBar = $MarginContainer/VBoxContainer/PlayerHealthBar
@onready var _player_health_label: Label = $MarginContainer/VBoxContainer/PlayerHealthBar/HealthLabel
@onready var _boss_health_container: VBoxContainer = $MarginContainer/VBoxContainer/BossHealthContainer
@onready var _boss_health_bar: ProgressBar = $MarginContainer/VBoxContainer/BossHealthContainer/BossHealthBar
@onready var _boss_label: Label = $MarginContainer/VBoxContainer/BossHealthContainer/BossLabel
@onready var _score_label: Label = $MarginContainer/VBoxContainer/ScoreContainer/ScoreLabel
@onready var _kill_label: Label = $MarginContainer/VBoxContainer/ScoreContainer/KillLabel
@onready var _mode_indicator: Label = $MarginContainer/VBoxContainer/ModeIndicator
@onready var _ammo_label: Label = $MarginContainer/VBoxContainer/AmmoContainer/AmmoLabel


func _ready() -> void:
	EventBus.player_health_changed.connect(_on_player_health)
	EventBus.boss_health_changed.connect(_on_boss_health)
	EventBus.boss_spawned.connect(_on_boss_spawned)
	EventBus.boss_died.connect(_on_boss_died)
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.attack_mode_changed.connect(_on_mode_changed)
	EventBus.player_ammo_changed.connect(_on_ammo_changed)
	EventBus.player_reload_state_changed.connect(_on_reload_state)
	EventBus.player_died.connect(_on_player_died)
	EventBus.level_completed.connect(_on_level_completed)

	_boss_health_container.visible = false


func _on_player_health(current: float, maximum: float) -> void:
	_player_health_bar.max_value = maximum
	_player_health_bar.value = current
	_player_health_label.text = "%d / %d" % [int(current), int(maximum)]

	# 血量低时变色
	if current / maximum < 0.3:
		_player_health_bar.modulate = Color.RED
	else:
		_player_health_bar.modulate = Color.GREEN


func _on_boss_spawned(_boss_node: Node) -> void:
	_boss_health_container.visible = true


func _on_boss_health(current: float, maximum: float) -> void:
	_boss_health_bar.max_value = maximum
	_boss_health_bar.value = current
	if has_node("MarginContainer/VBoxContainer/BossHealthContainer/BossHealthLabel"):
		$MarginContainer/VBoxContainer/BossHealthContainer/BossHealthLabel.text = "BOSS: %d / %d" % [int(current), int(maximum)]


func _on_boss_died() -> void:
	_boss_health_container.visible = false


func _on_score_changed(new_score: int) -> void:
	_score_label.text = "Score: %d" % new_score
	_kill_label.text = "Kills: %d" % GameManager.get_kill_count()


func _on_mode_changed(mode: String) -> void:
	match mode:
		"melee":
			_mode_indicator.text = "[Sword] Melee"
			_mode_indicator.modulate = Color.CYAN
		"ranged":
			_mode_indicator.text = "[Gun] Ranged"
			_mode_indicator.modulate = Color.ORANGE


func _on_ammo_changed(current: int, maximum: int) -> void:
	if _ammo_label:
		_ammo_label.text = "Ammo: %d / %d" % [current, maximum]


func _on_reload_state(is_reloading: bool) -> void:
	if is_reloading and _ammo_label:
		_ammo_label.text = "RELOADING..."
		_ammo_label.modulate = Color.YELLOW
	elif _ammo_label:
		_ammo_label.modulate = Color.WHITE


func _on_player_died() -> void:
	# 切换到游戏结束界面
	EventBus.scene_transition_request.emit("res://scene/ui/game_over.tscn")


func _on_level_completed() -> void:
	EventBus.scene_transition_request.emit("res://scene/ui/victory.tscn")
