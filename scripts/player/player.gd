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
@export var melee_range: float = 80.0         ## 近战判定距离
@export var melee_knockback: float = 150.0    ## 近战击退力度

# ========== 上劈攻击参数 ==========
@export var upslash_damage: float = 22.0     ## 上劈伤害（高于普通近战）
@export var upslash_cooldown: float = 0.5    ## 上劈冷却
@export var upslash_knockback: float = 200.0 ## 上劈击退（向上击飞）

# ========== 远程攻击参数 ==========
@export var ranged_damage: float = 20.0
@export var ranged_cooldown: float = 0.5     ## 射击冷却
@export var bullet_speed: float = 800.0       ## 子弹速度
@export var magazine_size: int = 6            ## 弹匣容量
@export var reload_time: float = 1.2          ## 换弹时间
@export var max_reserve_ammo: int = 99        ## 备弹上限
@export var start_reserve_ammo: int = 18      ## 开局备弹

# ========== 切换参数 ==========
@export var switch_cooldown: float = 0.25    ## 切换攻击模式冷却

# ========== 节点引用 ==========
@onready var _animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _health_component: HealthComponent = $HealthComponent
@onready var _melee_hitbox: Area2D = $MeleeHitBox
@onready var _melee_collision: CollisionShape2D = $MeleeHitBox/CollisionShape2D
@onready var _upslash_hitbox: Area2D = $UpSlashHitBox
@onready var _upslash_collision: CollisionShape2D = $UpSlashHitBox/CollisionShape2D
@onready var _ranged_spawn: Marker2D = $RangedSpawnPoint
@onready var _drone: AnimatedSprite2D = $Drone

# ========== 状态变量 ==========
var _attack_mode: AttackMode = AttackMode.MELEE
var _melee_timer: float = 0.0
var _ranged_timer: float = 0.0
var _switch_timer: float = 0.0
var _is_attacking: bool = false
var _upslash_timer: float = 0.0             ## 上劈冷却计时器
var _current_ammo: int = 6                   ## 当前弹药
var _reserve_ammo: int = 18                  ## 备弹
var _is_reloading: bool = false              ## 是否正在换弹
var _reload_timer: float = 0.0               ## 换弹计时器
var _facing_dir: int = 1                     ## 面朝方向: 1=右, -1=左

# ========== 入场动画 ==========
## 入场阶段: 0=下落中, 1=着陆, 2=对话, 3=完成
var _entry_phase: int = 0
var _entry_timer: float = 0.0
var _entry_start_y: float = 50.0             ## 起始高度（略高于地面即可）
var _entry_dialogue_enabled: bool = true     ## 是否播放入场对话（BOSS关关闭）

## 预加载子弹场景
var _bullet_scene: PackedScene = preload("res://scene/weapons/bullet.tscn")

## 预加载光剑特效场景
var _lightsaber_scene: PackedScene = preload("res://scene/effects/lightsaber_effect.tscn")


func _ready() -> void:
	_melee_collision.disabled = true
	_upslash_collision.disabled = true

	if GameManager.skip_entry_dialogue:
		_entry_dialogue_enabled = false
		GameManager.skip_entry_dialogue = false

	# 加入群组供其他系统查找
	add_to_group("player")
	# 连接血量组件信号
	_health_component.health_changed.connect(_on_player_health_changed)
	_health_component.died.connect(_on_player_died)

	# 连接近战碰撞
	_melee_hitbox.body_entered.connect(_on_melee_hit)
	# 连接上劈碰撞
	_upslash_hitbox.body_entered.connect(_on_upslash_hit)

	_reserve_ammo = start_reserve_ammo
	_drone.play("new_animation")
	# 发送初始血量
	EventBus.player_health_changed.emit(_health_component.current_health, _health_component.max_health)
	# 发送初始弹药
	EventBus.player_ammo_changed.emit(_current_ammo, magazine_size, _reserve_ammo)

	# 入场动画：将玩家抬到高空，下落入场
	_start_entry()


func _physics_process(delta: float) -> void:
	# 设置面板打开时暂停玩家一切操作
	if GlobalUI.is_settings_open():
		_update_animation()
		move_and_slide()
		return

	# 入场动画不受GameManager状态限制（场景过渡期间也需要下落）
	if _entry_phase < 3:
		_process_entry(delta)
		_update_animation()
		move_and_slide()
		return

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
	if _upslash_timer > 0.0:
		_upslash_timer -= delta
		if _upslash_timer <= 0.0:
			_disable_upslash_hitbox()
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
		_facing_dir = 1 if input_h > 0.0 else -1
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
		if _attack_mode != AttackMode.RANGED:
			_attack_mode = AttackMode.RANGED
			_drone.visible = true
			EventBus.attack_mode_changed.emit("ranged")

	if _switch_timer > 0.0:
		return

	# W+J 组合键 → 上劈攻击（W 不参与输入映射，直接检测物理键）
	var w_held: bool = Input.is_key_pressed(KEY_W)

	if Input.is_action_just_pressed("attack_melee"):
		if w_held and _attack_mode == AttackMode.MELEE and _upslash_timer <= 0.0:
			# W + J → 上劈攻击
			_perform_upslash_attack()
		elif _attack_mode != AttackMode.MELEE:
			_switch_to_melee()
		elif _melee_timer <= 0.0:
			_perform_melee_attack()

	if Input.is_action_just_pressed("attack_ranged"):
		if _is_reloading:
			return
		if _attack_mode != AttackMode.RANGED:
			_switch_to_ranged()
		elif _current_ammo <= 0:
			_start_reload()
		elif _ranged_timer <= 0.0:
			_perform_ranged_attack()


func _switch_to_melee() -> void:
	_attack_mode = AttackMode.MELEE
	_switch_timer = switch_cooldown
	_is_attacking = true
	EventBus.attack_mode_changed.emit("melee")
	AudioManager.play_gunload()
	_drone.visible = false


func _switch_to_ranged() -> void:
	_attack_mode = AttackMode.RANGED
	_switch_timer = switch_cooldown
	_is_attacking = true
	EventBus.attack_mode_changed.emit("ranged")
	AudioManager.play_gunload()
	_drone.visible = true


func _perform_melee_attack() -> void:
	_melee_timer = melee_cooldown
	_is_attacking = true

	# 启用近战碰撞盒
	_enable_melee_hitbox()

	# 生成光剑特效
	_spawn_lightsaber_effect()

	# 攻击结束后关闭碰撞盒
	get_tree().create_timer(0.15).timeout.connect(_disable_melee_hitbox)


func _perform_ranged_attack() -> void:
	_ranged_timer = ranged_cooldown
	_is_attacking = true

	# 消耗弹药
	_current_ammo -= 1
	EventBus.player_ammo_changed.emit(_current_ammo, magazine_size, _reserve_ammo)

	# 播放射击音效
	AudioManager.play_gunshot()

	# 生成子弹 — 跟随面朝方向
	if _bullet_scene and _ranged_spawn:
		_ranged_spawn.position.x = 40.0 * _facing_dir
		var bullet: Node = _bullet_scene.instantiate()
		get_tree().current_scene.add_child(bullet)
		bullet.global_position = _ranged_spawn.global_position
		var shoot_dir: Vector2 = Vector2(_facing_dir, 0)
		bullet.setup(ranged_damage, bullet_speed, shoot_dir)


func _enable_melee_hitbox() -> void:
	_melee_collision.position = Vector2(40.0 * _facing_dir, -10.0)
	_melee_collision.disabled = false


func _disable_melee_hitbox() -> void:
	_melee_collision.disabled = true


func _spawn_lightsaber_effect() -> void:
	if not _lightsaber_scene:
		return

	var effect: LightsaberEffect = _lightsaber_scene.instantiate() as LightsaberEffect
	if not effect:
		return
	get_tree().current_scene.add_child(effect)

	effect.global_position = global_position + Vector2(35.0 * _facing_dir, -10.0)

	if _facing_dir < 0:
		effect.scale.x = -1.0


func _spawn_upslash_lightsaber_effect() -> void:
	if not _lightsaber_scene:
		return

	var effect: LightsaberEffect = _lightsaber_scene.instantiate() as LightsaberEffect
	if not effect:
		return
	get_tree().current_scene.add_child(effect)

	effect.global_position = global_position + Vector2(10.0 * _facing_dir, -30.0)
	effect.blade_color = Color(0.9, 0.75, 0.1, 1.0)
	effect.rotation = -PI / 2.0


func _perform_upslash_attack() -> void:
	_upslash_timer = upslash_cooldown
	_is_attacking = true

	# 启用上劈碰撞盒
	_enable_upslash_hitbox()

	# 生成上劈光剑特效
	_spawn_upslash_lightsaber_effect()

	# 攻击结束后关闭碰撞盒
	get_tree().create_timer(0.2).timeout.connect(_disable_upslash_hitbox)


func _enable_upslash_hitbox() -> void:
	_upslash_collision.disabled = false


func _disable_upslash_hitbox() -> void:
	_upslash_collision.disabled = true


func _on_upslash_hit(body: Node2D) -> void:
	if not body.has_method("take_damage"):
		return

	body.take_damage(upslash_damage, false)

	# 向上击飞效果 — 检查目标是否免疫击退
	if body is CharacterBody2D:
		var is_immune: bool = body.has_method("is_knockback_immune") and body.is_knockback_immune()
		if not is_immune:
			var knockback: Vector2 = Vector2(0, -upslash_knockback)
			body.velocity += knockback
			if body.has_method("apply_knockback"):
				body.apply_knockback(knockback)

	EventBus.damage_number_request.emit(int(upslash_damage), body.global_position + Vector2(0, -40), true)


func _start_reload() -> void:
	if _is_reloading or _current_ammo >= magazine_size:
		return
	if _reserve_ammo <= 0:
		return

	_is_reloading = true
	_reload_timer = reload_time
	_is_attacking = true
	EventBus.player_reload_state_changed.emit(true)
	AudioManager.play_gunload()


func _finish_reload() -> void:
	_is_reloading = false
	var need: int = magazine_size - _current_ammo
	var take: int = mini(need, _reserve_ammo)
	_current_ammo += take
	_reserve_ammo -= take
	_is_attacking = false
	EventBus.player_ammo_changed.emit(_current_ammo, magazine_size, _reserve_ammo)
	EventBus.player_reload_state_changed.emit(false)


func _on_melee_hit(body: Node2D) -> void:
	if not body.has_method("take_damage"):
		return

	body.take_damage(melee_damage, false)

	# 击退效果 — 检查目标是否免疫击退
	if body is CharacterBody2D:
		var is_immune: bool = body.has_method("is_knockback_immune") and body.is_knockback_immune()
		if not is_immune:
			var knockback_dir: Vector2 = (body.global_position - global_position).normalized()
			knockback_dir.x = maxf(knockback_dir.x, 0.1)
			body.velocity += knockback_dir * melee_knockback
			if body.has_method("apply_knockback"):
				body.apply_knockback(knockback_dir * melee_knockback)

	# 伤害数字
	EventBus.damage_number_request.emit(int(melee_damage), body.global_position + Vector2(0, -30), false)


func _update_animation() -> void:
	var anim_name: String = "normol_right"

	var input_h: float = Input.get_axis("move_left", "move_right")

	if _is_attacking and _upslash_timer > 0.0:
		anim_name = "normol_up"
	elif _is_attacking:
		# 攻击动画跟随面朝方向
		anim_name = "normol_right" if _facing_dir > 0 else "normol_left"
	else:
		if input_h != 0.0:
			anim_name = "normol_left" if input_h < 0.0 else "normol_right"
		elif not is_on_floor():
			anim_name = "normol_up"
		else:
			# idle 保持最后移动方向
			anim_name = "normol_right" if _facing_dir > 0 else "normol_left"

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


## 公开接口：增加备弹（由拾取物调用）
func add_reserve_ammo(amount: int) -> void:
	_reserve_ammo = clampi(_reserve_ammo + amount, 0, max_reserve_ammo)
	EventBus.player_ammo_changed.emit(_current_ammo, magazine_size, _reserve_ammo)


func _start_entry() -> void:
	_entry_phase = 0
	_entry_timer = 0.0
	# 将玩家抬到略高于地面的起始位置
	global_position.y = _entry_start_y
	velocity = Vector2.ZERO


func _process_entry(delta: float) -> void:
	match _entry_phase:
		0:  # 下落中
			# 只受重力
			velocity.y += gravity * delta
			velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
			if is_on_floor():
				_entry_phase = 1
				_entry_timer = 0.3
				velocity = Vector2.ZERO
				# 着陆微小弹跳感
				var bounce_tween: Tween = create_tween()
				bounce_tween.tween_property(_animated_sprite, "scale", Vector2(2.2, 1.8), 0.05)
				bounce_tween.tween_property(_animated_sprite, "scale", Vector2(2.0, 2.0), 0.1)
		1:  # 着陆停顿
			_entry_timer -= delta
			if _entry_timer <= 0.0:
				if _entry_dialogue_enabled:
					_entry_phase = 2
					_entry_timer = 2.5
					_show_dialogue()
				else:
					_finish_entry()
		2:  # 对话持续
			_entry_timer -= delta
			if _entry_timer <= 0.0:
				_finish_entry()
			else:
				velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.0 * delta)
				if not is_on_floor():
					velocity.y += gravity * delta
				else:
					velocity.y = 0.0


func _show_dialogue() -> void:
	# 播放说话音效
	AudioManager.play_talk()
	# 创建对话气泡
	var bubble: Control = Control.new()
	bubble.name = "EntryDialogue"

	var label: Label = Label.new()
	label.name = "DialogueLabel"
	label.text = "看来，就是这里了"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(1, 0.95, 0.8, 1))
	label.custom_minimum_size = Vector2(280, 40)

	bubble.add_child(label)
	add_child(bubble)
	bubble.position = Vector2(-140, -90)

	# 淡入效果
	bubble.modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(bubble, "modulate:a", 1.0, 0.3)
	# 2秒后淡出
	tween.tween_interval(1.5)
	tween.tween_property(bubble, "modulate:a", 0.0, 0.5)
	tween.tween_callback(bubble.queue_free)


func _finish_entry() -> void:
	_entry_phase = 3
	EventBus.player_entry_complete.emit()


## 入场动画是否已完成（供BossArenaManager等查询）
func is_entry_complete() -> bool:
	return _entry_phase >= 3

## 抑制入场对话（BOSS战场调用）
func suppress_entry_dialogue() -> void:
	_entry_dialogue_enabled = false
