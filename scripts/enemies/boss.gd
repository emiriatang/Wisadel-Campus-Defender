## Boss - BOSS控制器
## 拥有3种攻击技能：远程弹幕、近战挥击、范围冲击。
## 多阶段AI，根据血量变化切换行为模式。
class_name Boss
extends CharacterBody2D

## 战斗阶段枚举
enum BossPhase {
	PHASE_1,  ## 血量 > 66%
	PHASE_2,  ## 血量 33%-66%
	PHASE_3,  ## 血量 < 33%
}

## 攻击类型
enum AttackType {
	RANGED_BARRAGE,  ## 远程弹幕
	MELEE_SWIPE,     ## 近战挥击
	AREA_SHOCKWAVE,  ## 范围冲击
}

# ========== 基础参数 ==========
@export var max_health: float = 500.0
@export var move_speed: float = 60.0
@export var action_cooldown: float = 2.0  ## 基础行动冷却

# ========== 攻击参数 ==========
@export var barrage_damage: float = 15.0
@export var barrage_bullet_count: int = 5
@export var swipe_damage: float = 25.0
@export var swipe_range: float = 80.0
@export var shockwave_damage: float = 30.0
@export var shockwave_range: float = 200.0

# ========== 节点引用 ==========
@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _health_component: HealthComponent = $HealthComponent
@onready var _warning_area: Sprite2D = $WarningArea if has_node("WarningArea") else null
@onready var _melee_hitbox: Area2D = $MeleeHitBox if has_node("MeleeHitBox") else null

# ========== 状态变量 ==========
var _target: Player = null
var _current_phase: BossPhase = BossPhase.PHASE_1
var _action_timer: float = 0.0
var _is_attacking: bool = false
var _is_dead: bool = false
var _current_action: AttackType = AttackType.RANGED_BARRAGE
var _spawned_bullets: Array[Node] = []
var _player_entered: bool = false

## 预加载子弹
var _bullet_scene: PackedScene = preload("res://scene/weapons/bullet.tscn")


func _ready() -> void:
	_health_component.max_health = max_health
	_health_component.current_health = max_health
	_health_component.health_changed.connect(_on_health_changed)
	_health_component.died.connect(_on_died)
	_health_component.damage_taken.connect(_on_damage_taken)

	if _warning_area:
		_warning_area.visible = false

	if _melee_hitbox:
		_melee_hitbox.body_entered.connect(_on_melee_hit_body)

	_action_timer = action_cooldown
	EventBus.boss_spawned.emit(self)
	EventBus.boss_health_changed.emit(max_health, max_health)


func _physics_process(delta: float) -> void:
	if _is_dead:
		return

	if not _player_entered:
		return

	_update_timers(delta)
	_update_move(delta)
	move_and_slide()

	if not _is_attacking:
		_decide_action(delta)


func _update_timers(delta: float) -> void:
	if _action_timer > 0.0 and not _is_attacking:
		_action_timer -= delta


func _update_move(delta: float) -> void:
	if _is_attacking or not _target:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.0 * delta)
		return

	# BOSS与玩家保持一定距离
	var dist: float = global_position.distance_to(_target.global_position)
	var ideal_dist: float = 200.0
	var dir: Vector2 = (_target.global_position - global_position).normalized()

	if absf(dist - ideal_dist) > 30.0:
		var move_dir: float = signf(dist - ideal_dist)
		velocity.x = move_toward(velocity.x, dir.x * move_speed * move_dir, move_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.0 * delta)

	# 水平翻转
	if _sprite and _target:
		_sprite.flip_h = _target.global_position.x < global_position.x


func _decide_action(_delta: float) -> void:
	if _action_timer > 0.0:
		return

	# 根据阶段和距离选择攻击
	var attacks: Array[AttackType] = []
	var dist: float = 9999.0
	if _target:
		dist = global_position.distance_to(_target.global_position)

	if dist < 120.0:
		attacks = [AttackType.MELEE_SWIPE, AttackType.AREA_SHOCKWAVE]
	else:
		attacks = [AttackType.RANGED_BARRAGE, AttackType.AREA_SHOCKWAVE]

	if _current_phase == BossPhase.PHASE_3:
		attacks.append(AttackType.RANGED_BARRAGE)

	var chosen: AttackType = attacks[randi() % attacks.size()]
	_execute_attack(chosen)


func _execute_attack(attack: AttackType) -> void:
	_is_attacking = true
	_current_action = attack

	match attack:
		AttackType.RANGED_BARRAGE:
			_start_barrage()
		AttackType.MELEE_SWIPE:
			_start_swipe()
		AttackType.AREA_SHOCKWAVE:
			_start_shockwave()


func _start_barrage() -> void:
	# 蓄力预警
	if _warning_area:
		_warning_area.visible = true

	await get_tree().create_timer(0.6).timeout

	if _warning_area:
		_warning_area.visible = false

	if _is_dead:
		return

	# 发射弹幕
	var bullet_count: int = barrage_bullet_count
	if _current_phase >= BossPhase.PHASE_2:
		bullet_count += 2
	if _current_phase >= BossPhase.PHASE_3:
		bullet_count += 3

	if not _target:
		return

	var base_dir: Vector2 = (_target.global_position - global_position).normalized()

	for i in range(bullet_count):
		if _is_dead:
			break
		var angle: float = (i - (bullet_count - 1) * 0.5) * 0.15
		var dir: Vector2 = base_dir.rotated(angle)

		var bullet: Bullet = _bullet_scene.instantiate() as Bullet
		bullet.setup(barrage_damage, 400.0, dir)
		bullet.global_position = global_position + Vector2(0, -20)
		get_tree().current_scene.add_child(bullet)
		_spawned_bullets.append(bullet)

		await get_tree().create_timer(0.1).timeout

	_finish_attack()


func _start_swipe() -> void:
	# 蓄力预警
	if _warning_area:
		_warning_area.visible = true
		_warning_area.modulate = Color.RED

	await get_tree().create_timer(0.5).timeout

	if _warning_area:
		_warning_area.visible = false
		_warning_area.modulate = Color.WHITE

	if _is_dead:
		return

	# 挥击判定
	if _melee_hitbox:
		_melee_hitbox.monitoring = true

	AudioManager.play_sword()

	# 短暂判定窗口
	await get_tree().create_timer(0.2).timeout

	if _melee_hitbox:
		_melee_hitbox.monitoring = false

	_finish_attack()


func _start_shockwave() -> void:
	# 大范围预警
	if _warning_area:
		_warning_area.visible = true
		_warning_area.modulate = Color.YELLOW
		_warning_area.scale = Vector2(3.0, 3.0)

	await get_tree().create_timer(0.8).timeout

	if _warning_area:
		_warning_area.visible = false
		_warning_area.modulate = Color.WHITE
		_warning_area.scale = Vector2(1.0, 1.0)

	if _is_dead:
		return

	# 范围伤害判定
	if _target:
		var dist: float = global_position.distance_to(_target.global_position)
		if dist < shockwave_range:
			_target.take_damage(shockwave_damage, false)
			EventBus.damage_number_request.emit(int(shockwave_damage), _target.global_position + Vector2(0, -40), false)

	AudioManager.play_explosion()

	_finish_attack()


func _finish_attack() -> void:
	_is_attacking = false
	_action_timer = action_cooldown * (0.7 if _current_phase >= BossPhase.PHASE_2 else 1.0)


func _on_melee_hit_body(body: Node2D) -> void:
	if body is Player:
		body.take_damage(swipe_damage, false)
		EventBus.damage_number_request.emit(int(swipe_damage), body.global_position + Vector2(0, -40), false)


## 受到伤害
func take_damage(amount: float, is_critical: bool = false) -> void:
	if _is_dead:
		return
	_health_component.take_damage(amount, is_critical)


## 受到击退（BOSS免疫击退）
func apply_knockback(_force: Vector2) -> void:
	pass


func _on_health_changed(current: float, maximum: float) -> void:
	EventBus.boss_health_changed.emit(current, maximum)

	# 阶段切换
	var percent: float = current / maximum
	if percent <= 0.33:
		_current_phase = BossPhase.PHASE_3
	elif percent <= 0.66:
		_current_phase = BossPhase.PHASE_2
	else:
		_current_phase = BossPhase.PHASE_1


func _on_damage_taken(_damage: float, _is_critical: bool) -> void:
	if _sprite:
		var tween: Tween = create_tween()
		tween.tween_property(_sprite, "modulate", Color.RED, 0.05)
		tween.tween_property(_sprite, "modulate", Color.WHITE, 0.1)


func _on_died() -> void:
	_is_dead = true
	_is_attacking = false

	# 清理所有子弹
	for bullet in _spawned_bullets:
		if is_instance_valid(bullet):
			bullet.queue_free()
	_spawned_bullets.clear()

	AudioManager.play_explosion()
	GameManager.add_score(500)

	# 死亡动画
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	await tween.finished

	EventBus.boss_died.emit()
	queue_free()


## 设置目标
func set_target(player: Player) -> void:
	_target = player


## 玩家已进入BOSS场地
func on_player_entered() -> void:
	_player_entered = true
