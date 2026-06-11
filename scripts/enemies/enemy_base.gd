## EnemyBase - 敌人基类
## 所有敌人的基础类。提供血量和受击反馈。
class_name EnemyBase
extends CharacterBody2D

## 敌人状态枚举
enum EnemyState {
	IDLE,
	FALLING,
	CHASING,
	ATTACKING,
	DEAD,
	KNOCKED_BACK,
}

## 死亡信号
signal enemy_died

## 击杀分数
@export var score_value: int = 10

# ========== 基础参数 ==========
@export var max_health: float = 30.0
@export var move_speed: float = 80.0
@export var attack_damage: float = 10.0
@export var attack_cooldown: float = 1.0
@export var knockback_resistance: float = 0.5  ## 击退抗性 [0.0-1.0]
@export var gravity: float = 980.0            ## 重力加速度

# ========== 引用 ==========
@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _health_component: HealthComponent = $HealthComponent
@onready var _anim_player: AnimationPlayer = $AnimationPlayer if has_node("AnimationPlayer") else null

# ========== 状态变量 ==========
var _state: EnemyState = EnemyState.IDLE
var _attack_timer: float = 0.0
var _target: Player = null
var _is_dead: bool = false
var _stun_timer: float = 0.0

var _ammo_pickup_scene: PackedScene = preload("res://scene/items/ammo_pickup.tscn")


func _ready() -> void:
	_health_component.max_health = max_health
	_health_component.current_health = max_health
	_health_component.health_changed.connect(_on_health_changed)
	_health_component.died.connect(_on_died)
	_health_component.damage_taken.connect(_on_damage_taken)


func _physics_process(delta: float) -> void:
	if _is_dead:
		# 死亡后仍受重力，继续 move_and_slide 以处理击飞
		velocity.y += gravity * delta
		move_and_slide()
		return

	# 统一重力
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	_update_timers(delta)
	_update_state_machine(delta)
	move_and_slide()


func _update_timers(delta: float) -> void:
	if _attack_timer > 0.0:
		_attack_timer -= delta
	if _stun_timer > 0.0:
		_stun_timer -= delta


func _update_state_machine(_delta: float) -> void:
	match _state:
		EnemyState.IDLE:
			_state_idle(_delta)
		EnemyState.FALLING:
			_state_falling(_delta)
		EnemyState.CHASING:
			_state_chasing(_delta)
		EnemyState.ATTACKING:
			_state_attacking(_delta)
		EnemyState.KNOCKED_BACK:
			_state_knocked_back(_delta)
		EnemyState.DEAD:
			pass


func _state_idle(_delta: float) -> void:
	if _target:
		_change_state(EnemyState.CHASING)


func _state_falling(_delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
		velocity.x = 0.0
		_change_state(EnemyState.CHASING)


func _state_chasing(_delta: float) -> void:
	if not _target:
		velocity.x = 0.0
		return

	var direction: Vector2 = (_target.global_position - global_position).normalized()
	velocity.x = direction.x * move_speed

	# 检测是否在攻击范围
	if global_position.distance_to(_target.global_position) < 40.0 and _attack_timer <= 0.0:
		_change_state(EnemyState.ATTACKING)


func _state_attacking(_delta: float) -> void:
	if _target and _attack_timer <= 0.0:
		_attack_timer = attack_cooldown
		_perform_attack()

	_change_state(EnemyState.CHASING)


func _state_knocked_back(_delta: float) -> void:
	if _stun_timer <= 0.0 and is_on_floor():
		velocity = velocity.move_toward(Vector2.ZERO, 400.0 * _delta)
		if velocity.length() < 20.0:
			_change_state(EnemyState.CHASING)


func _perform_attack() -> void:
	if _target:
		_target.take_damage(attack_damage, false)
		EventBus.damage_number_request.emit(int(attack_damage), _target.global_position, false)


## 受到伤害 [param amount, param is_critical]
func take_damage(amount: float, is_critical: bool = false) -> void:
	if _is_dead:
		return
	_health_component.take_damage(amount, is_critical)


## 受到击退 [param force]
func apply_knockback(force: Vector2) -> void:
	if _is_dead:
		return

	var adjusted_force: Vector2 = force * (1.0 - knockback_resistance)
	velocity += adjusted_force
	_stun_timer = 0.3
	_change_state(EnemyState.KNOCKED_BACK)


func _on_health_changed(_current: float, _max: float) -> void:
	pass


func _on_damage_taken(_damage: float, _is_critical: bool) -> void:
	if _sprite:
		# 受击闪烁
		var tween: Tween = create_tween()
		tween.tween_property(_sprite, "modulate", Color.RED, 0.05)
		tween.tween_property(_sprite, "modulate", Color.WHITE, 0.1)


func _on_died() -> void:
	_is_dead = true
	_change_state(EnemyState.DEAD)
	enemy_died.emit()

	# 禁用碰撞（死亡后不阻挡）
	collision_layer = 0
	collision_mask = 0

	# 死亡击飞效果
	velocity = Vector2(randf_range(-100.0, 100.0), -250.0)

	# 播放死亡音效
	AudioManager.play_monster_die()

	# 加分
	GameManager.add_score(score_value)
	GameManager.add_kill()

	# 全局事件
	EventBus.enemy_killed.emit(name, global_position)

	# 掉落备弹
	_spawn_ammo_drop()

	# 闪烁红色 → 渐隐消失
	if _sprite:
		_sprite.modulate = Color.RED
		var tween: Tween = create_tween()
		tween.tween_interval(0.25)
		tween.tween_property(_sprite, "modulate:a", 0.0, 0.4)
		tween.parallel().tween_property(_sprite, "scale", Vector2(0.3, 0.3), 0.4)

	await get_tree().create_timer(0.7).timeout
	queue_free()


func _change_state(new_state: EnemyState) -> void:
	_state = new_state


func _spawn_ammo_drop() -> void:
	if not _ammo_pickup_scene:
		return
	# 50% 概率掉落
	if randf() > 0.5:
		return
	var drop: Node2D = _ammo_pickup_scene.instantiate()
	drop.global_position = global_position + Vector2(randf_range(-10.0, 10.0), -10.0)
	get_tree().current_scene.add_child(drop)


## 设置目标玩家
func set_target(player: Player) -> void:
	_target = player


## 是否已死亡
func is_dead() -> bool:
	return _is_dead
