## Player - 玩家主控制器
## CharacterBody2D。WASD自由移动 + 双模式攻击系统。
class_name Player
extends CharacterBody2D

## 攻击模式枚举
enum AttackMode {
	MELEE,
	RANGED,
}

# ========== 移动参数 ==========
@export var move_speed: float = 250.0        ## 基础移动速度
@export var gravity: float = 980.0            ## 重力加速度
@export var jump_velocity: float = -420.0     ## 跳跃初速度

# ========== 近战攻击参数 ==========
@export var melee_damage: float = 15.0
@export var melee_cooldown: float = 0.35     ## 挥刀冷却
@export var melee_range: float = 50.0         ## 近战判定距离
@export var melee_knockback: float = 150.0    ## 近战击退力度

# ========== 远程攻击参数 ==========
@export var ranged_damage: float = 20.0
@export var ranged_cooldown: float = 0.5     ## 射击冷却
@export var bullet_speed: float = 800.0       ## 子弹速度
@export var magazine_size: int = 6            ## 弹匣容量
@export var reload_time: float = 1.2          ## 换弹时间

# ========== 切换参数 ==========
@export var switch_cooldown: float = 0.25    ## 切换攻击模式冷却

# ========== 节点引用 ==========
@onready var _animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _health_component: HealthComponent = $HealthComponent
@onready var _melee_hitbox: Area2D = $MeleeHitBox
@onready var _melee_collision: CollisionShape2D = $MeleeHitBox/CollisionShape2D
@onready var _ranged_spawn: Marker2D = $RangedSpawnPoint
@onready var _camera: Camera2D = $Camera2D

# ========== 状态变量 ==========
var _attack_mode: AttackMode = AttackMode.MELEE
var _melee_timer: float = 0.0
var _ranged_timer: float = 0.0
var _switch_timer: float = 0.0
var _is_attacking: bool = false
var _current_ammo: int = 6                   ## 当前弹药
var _is_reloading: bool = false              ## 是否正在换弹
var _reload_timer: float = 0.0               ## 换弹计时器

## 预加载子弹场景
var _bullet_scene: PackedScene = preload("res://scene/weapons/bullet.tscn")


func _ready() -> void:
	_melee_collision.disabled = true

	# 加入群组供其他系统查找
	add_to_group("player")
	if _camera:
		_camera.add_to_group("game_camera")

	# 连接血量组件信号
	_health_component.health_changed.connect(_on_player_health_changed)
	_health_component.died.connect(_on_player_died)

	# 连接近战碰撞
	_melee_hitbox.body_entered.connect(_on_melee_hit)

	# 发送初始血量
	EventBus.player_health_changed.emit(_health_component.current_health, _health_component.max_health)
	# 发送初始弹药
	EventBus.player_ammo_changed.emit(_current_ammo, magazine_size)


func _physics_process(delta: float) -> void:
	if not GameManager.is_playing():
		return

	_update_timers(delta)
	_update_movement(delta)
	_update_attack_input()
	_update_animation()

	move_and_slide()


func _update_timers(delta: float) -> void:
	if _melee_timer > 0.0:
		_melee_timer -= delta
		if _melee_timer <= 0.0:
			_disable_melee_hitbox()
	if _ranged_timer > 0.0:
		_ranged_timer -= delta
	if _switch_timer > 0.0:
		_switch_timer -= delta
		if _switch_timer <= 0.0:
			_is_attacking = false
	# 换弹计时
	if _is_reloading:
		_reload_timer -= delta
		if _reload_timer <= 0.0:
			_finish_reload()


func _update_movement(delta: float) -> void:
	# 重力
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	# 水平移动 A/D
	var input_h: float = Input.get_axis("move_left", "move_right")
	if input_h != 0.0:
		velocity.x = input_h * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 4.0 * delta)

	# 跳跃 W
	if Input.is_action_just_pressed("move_up") and is_on_floor():
		velocity.y = jump_velocity

	# 下方向 S — 可选快速下落
	if Input.is_action_pressed("move_down") and not is_on_floor():
		velocity.y += gravity * 0.5 * delta


func _update_attack_input() -> void:
	# 手动换弹 R键 — 任何时间都可用
	if Input.is_action_just_pressed("reload") and not _is_reloading and _current_ammo < magazine_size:
		_start_reload()
		# 如果不在远程模式则切换过去
		if _attack_mode != AttackMode.RANGED:
			_attack_mode = AttackMode.RANGED
			EventBus.attack_mode_changed.emit("ranged")

	if _switch_timer > 0.0:
		return

	if Input.is_action_just_pressed("attack_melee"):
		# 近战始终可用，不受换弹影响
		if _attack_mode != AttackMode.MELEE:
			_switch_to_melee()
		elif _melee_timer <= 0.0:
			_perform_melee_attack()

	if Input.is_action_just_pressed("attack_ranged"):
		if _is_reloading:
			return  # 换弹中不能射击

		if _attack_mode != AttackMode.RANGED:
			_switch_to_ranged()
		elif _current_ammo <= 0:
			# 空弹自动换弹
			_start_reload()
		elif _ranged_timer <= 0.0:
			_perform_ranged_attack()


func _switch_to_melee() -> void:
	_attack_mode = AttackMode.MELEE
	_switch_timer = switch_cooldown
	_is_attacking = true
	EventBus.attack_mode_changed.emit("melee")
	AudioManager.play_gunload()


func _switch_to_ranged() -> void:
	_attack_mode = AttackMode.RANGED
	_switch_timer = switch_cooldown
	_is_attacking = true
	EventBus.attack_mode_changed.emit("ranged")
	AudioManager.play_gunload()


func _perform_melee_attack() -> void:
	_melee_timer = melee_cooldown
	_is_attacking = true

	# 播放挥刀音效
	AudioManager.play_sword()

	# 启用近战碰撞盒
	_enable_melee_hitbox()

	# 攻击结束后关闭碰撞盒
	get_tree().create_timer(0.15).timeout.connect(_disable_melee_hitbox)


func _perform_ranged_attack() -> void:
	_ranged_timer = ranged_cooldown
	_is_attacking = true

	# 消耗弹药
	_current_ammo -= 1
	EventBus.player_ammo_changed.emit(_current_ammo, magazine_size)

	# 播放射击音效
	AudioManager.play_gunshot()

	# 生成子弹 — 根据当前面向方向发射
	if _bullet_scene and _ranged_spawn:
		var bullet: Node = _bullet_scene.instantiate()
		get_tree().current_scene.add_child(bullet)
		bullet.global_position = _ranged_spawn.global_position
		# 面朝方向：根据水平输入或默认朝右
		var input_h: float = Input.get_axis("move_left", "move_right")
		var shoot_dir: Vector2 = Vector2.RIGHT
		if input_h < 0.0:
			shoot_dir = Vector2.LEFT
		elif input_h > 0.0:
			shoot_dir = Vector2.RIGHT
		bullet.setup(ranged_damage, bullet_speed, shoot_dir)


func _enable_melee_hitbox() -> void:
	_melee_collision.disabled = false


func _disable_melee_hitbox() -> void:
	_melee_collision.disabled = true


func _start_reload() -> void:
	if _is_reloading or _current_ammo >= magazine_size:
		return

	_is_reloading = true
	_reload_timer = reload_time
	_is_attacking = true
	EventBus.player_reload_state_changed.emit(true)
	AudioManager.play_gunload()


func _finish_reload() -> void:
	_is_reloading = false
	_current_ammo = magazine_size
	_is_attacking = false
	EventBus.player_ammo_changed.emit(_current_ammo, magazine_size)
	EventBus.player_reload_state_changed.emit(false)


func _on_melee_hit(body: Node2D) -> void:
	if not body.has_method("take_damage"):
		return

	body.take_damage(melee_damage, false)

	# 击退效果
	if body is CharacterBody2D:
		var knockback_dir: Vector2 = (body.global_position - global_position).normalized()
		knockback_dir.x = maxf(knockback_dir.x, 0.1)
		body.velocity += knockback_dir * melee_knockback
		if body.has_method("apply_knockback"):
			body.apply_knockback(knockback_dir * melee_knockback)

	# 伤害数字
	EventBus.damage_number_request.emit(int(melee_damage), body.global_position + Vector2(0, -30), false)


func _update_animation() -> void:
	var anim_name: String = "normol_right"

	# 移动方向决定动画
	var input_h: float = Input.get_axis("move_left", "move_right")
	var input_v: float = Input.get_axis("move_up", "move_down")

	if _is_attacking:
		# 攻击中保持面向方向
		if input_h < 0.0:
			anim_name = "normol_left"
		elif input_h > 0.0:
			anim_name = "normol_right"
		elif input_v < 0.0:
			anim_name = "normol_up"
		elif input_v > 0.0:
			anim_name = "normol_down"
		else:
			# 保持当前动画
			anim_name = "normol_right" if _attack_mode == AttackMode.MELEE else "normol_down"
	else:
		if input_h != 0.0:
			anim_name = "normol_left" if input_h < 0.0 else "normol_right"
		elif input_v != 0.0:
			anim_name = "normol_up" if input_v < 0.0 else "normol_down"
		else:
			anim_name = "normol_right"  # idle默认向右

	_animated_sprite.play(anim_name)


func _on_player_health_changed(current_health: float, max_health: float) -> void:
	EventBus.player_health_changed.emit(current_health, max_health)


func _on_player_died() -> void:
	EventBus.player_died.emit()


## 公开接口：受到伤害
func take_damage(amount: float, is_critical: bool = false) -> void:
	_health_component.take_damage(amount, is_critical)
	EventBus.damage_number_request.emit(int(amount), global_position + Vector2(0, -50), is_critical)


## 公开接口：得到治疗
func heal(amount: float) -> void:
	_health_component.heal(amount)
