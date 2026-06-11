## HUD - 游戏主界面
## 玩家血条/弹药/分数 → 左上角；BOSS血条 → 顶部居中。
class_name HUD
extends CanvasLayer

# ========== 左上玩家面板 ==========
@onready var _player_health_bar: ProgressBar = $PlayerHealthBar
@onready var _player_health_label: Label = $PlayerHealthBar/HealthLabel
@onready var _mode_indicator: Label = $ModeIndicator
@onready var _ammo_label: Label = $AmmoLabel
@onready var _score_label: Label = $ScoreLabel
@onready var _kill_label: Label = $KillLabel

# ========== 中上BOSS面板 ==========
@onready var _boss_panel: Control = $BossPanel
@onready var _boss_health_bar: ProgressBar = $BossPanel/BossHealthBar
@onready var _boss_health_label: Label = $BossPanel/BossHealthBar/BossHealthLabel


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


func _on_player_health(current: float, maximum: float) -> void:
	_player_health_bar.max_value = maximum
	_player_health_bar.value = current
	_player_health_label.text = "%d / %d" % [int(current), int(maximum)]


func _on_boss_spawned(_boss_node: Node) -> void:
	_boss_panel.visible = true


func _on_boss_health(current: float, maximum: float) -> void:
	_boss_health_bar.max_value = maximum
	_boss_health_bar.value = current
	_boss_health_label.text = "BOSS: %d / %d" % [int(current), int(maximum)]


func _on_boss_died() -> void:
	_boss_panel.visible = false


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


func _on_ammo_changed(current: int, maximum: int, reserve: int) -> void:
	_ammo_label.text = "Ammo: %d / %d  | 备弹: %d" % [current, maximum, reserve]


func _on_reload_state(is_reloading: bool) -> void:
	if is_reloading:
		_ammo_label.text = "RELOADING..."
		_ammo_label.modulate = Color.YELLOW
	else:
		_ammo_label.modulate = Color.WHITE


func _on_player_died() -> void:
	AudioManager.play_talk()
	GameManager.set_state(GameManager.GameState.GAME_OVER)

	var overlay: Control = Control.new()
	overlay.name = "DeathOverlay"
	overlay.anchors_preset = 15
	overlay.mouse_filter = 2
	add_child(overlay)

	var bg: ColorRect = ColorRect.new()
	bg.anchors_preset = 15
	bg.color = Color(0, 0, 0, 0.6)
	bg.mouse_filter = 1
	overlay.add_child(bg)

	var label: Label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text = "这一世，我要夺回属于我的一切"
	label.add_theme_font_size_override("font_size", 32)
	label.add_theme_color_override("font_color", Color(1, 0.85, 0.4, 1))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(600, 60)
	overlay.add_child(label)
	label.position = Vector2(276, 120)

	var tween: Tween = create_tween()
	tween.tween_property(label, "modulate:a", 0.0, 0.0)
	tween.tween_property(label, "modulate:a", 1.0, 0.4)

	await get_tree().create_timer(2.5).timeout

	if not is_instance_valid(self):
		return
	GameManager.reduce_boss_hp()
	GameManager.reset()
	GameManager.skip_entry_dialogue = true
	get_tree().change_scene_to_file("res://scene/levels/main_level.tscn")


func _on_level_completed() -> void:
	GameManager.set_state(GameManager.GameState.VICTORY)
	AudioManager.play_bgm(AudioManager.BGMType.VICTORY)
	var portrait_tex: Texture2D = load("res://resources/texture/立绘_维什戴尔_skin2.png")

	var overlay: Control = Control.new()
	overlay.name = "CompletionOverlay"
	overlay.anchors_preset = 15
	overlay.mouse_filter = 2
	add_child(overlay)

	var bg: ColorRect = ColorRect.new()
	bg.anchors_preset = 15
	bg.color = Color(0, 0, 0, 0)
	bg.mouse_filter = 1
	overlay.add_child(bg)

	var portrait: TextureRect = TextureRect.new()
	portrait.texture = portrait_tex
	portrait.scale = Vector2(0.5, 0.5)
	portrait.modulate = Color(1, 1, 1, 0)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP
	portrait.mouse_filter = 1
	var p_left: float = 1152.0 * 0.5 + 1152.0 * 0.25 - 1024.0 * 0.5 * 0.5
	var p_top: float = 648.0 * 0.5 - 1024.0 * 0.5 * 0.5
	portrait.position = Vector2(p_left, p_top)
	overlay.add_child(portrait)

	var label: Label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text = "搞定了。孤身作战也没什么难的，只愿这一战落幕，所有人都能安稳如常。"
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(1, 0.95, 0.8, 1))
	label.add_theme_constant_override("line_separation", 8)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(460, 200)
	label.modulate = Color(1, 1, 1, 0)
	label.mouse_filter = 1
	overlay.add_child(label)
	label.position = Vector2(50, 224)

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(bg, "color:a", 0.6, 0.8)
	tween.tween_property(portrait, "modulate:a", 1.0, 0.8)
	await tween.finished

	await get_tree().create_timer(0.3).timeout

	AudioManager.play_talk()
	tween = create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.4)
	await tween.finished

	await get_tree().create_timer(3.0).timeout

	tween = create_tween()
	tween.tween_property(overlay, "modulate:a", 0.0, 0.6)
	await tween.finished

	if not is_instance_valid(self):
		return
	overlay.queue_free()
	EventBus.scene_transition_request.emit("res://scene/ui/credits_screen.tscn")
