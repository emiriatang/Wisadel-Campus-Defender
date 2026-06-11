class_name Boss
extends CharacterBody2D

enum BossPhase {
	PHASE_1,
	PHASE_2,
	PHASE_3,
}

enum AttackType {
	RANGED_BARRAGE,
}

# ========== 基础参数 ==========
@export var max_health: float = 2000.0
@export var move_speed: float = 150.0
@export var action_cooldown: float = 1.5
@export var hover_height: float = 150.0

# ========== 攻击参数 ==========
@export var contact_damage: float = 25.0
@export var contact_cooldown: float = 1.0
@export var barrage_damage: float = 20.0
@export var barrage_bullet_count: int = 4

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
var _contact_timer: float = 0.0
var _drift_angle: float = 0.0

var _bullet_scene: PackedScene = preload("res://scene/weapons/boss_bullet.tscn")


func _ready() -> void:
	var hp_multiplier: float = GameManager.get_boss_hp_multiplier()
	max_health *= hp_multiplier
	_health_component.max_health = max_health
	_health_component.current_health = max_health
	_health_component.health_changed.connect(_on_health_changed)
	_health_component.died.connect(_on_died)
	_health_component.damage_taken.connect(_on_damage_taken)

	if _warning_area:
		_warning_area.visible = false

	if _melee_hitbox:
		_melee_hitbox.body_entered.connect(_on_contact_hit)
		_melee_hitbox.monitoring = true

	_action_timer = action_cooldown
	EventBus.boss_spawned.emit(self)
	EventBus.boss_health_changed.emit(max_health, max_health)


func _physics_process(delta: float) -> void:
	if _is_dead:
		move_and_slide()
		return

	if not _player_entered:
		move_and_slide()
		return

	_update_timers(delta)
	_drift_angle += delta * 0.5
	_update_move(delta)
	move_and_slide()

	if not _is_attacking:
		_decide_action(delta)


func _update_timers(delta: float) -> void:
	if _action_timer > 0.0 and not _is_attacking:
		_action_timer -= delta
	if _contact_timer > 0.0:
		_contact_timer -= delta


func _update_move(delta: float) -> void:
	if _is_attacking or not _target:
		velocity = velocity.move_toward(Vector2.ZERO, move_speed * 2.0 * delta)
		return

	var target_pos: Vector2 = _target.global_position + Vector2(0, -hover_height)

	target_pos.x += sin(_drift_angle) * 60.0
	target_pos.y += cos(_drift_angle * 0.7) * 30.0

	var diff: Vector2 = target_pos - global_position
	velocity.x = move_toward(velocity.x, diff.x * 2.0, move_speed * delta)
	velocity.y = move_toward(velocity.y, diff.y * 1.5, move_speed * 0.6 * delta)

	if _sprite and _target:
		_sprite.flip_h = _target.global_position.x < global_position.x


func _decide_action(_delta: float) -> void:
	if _action_timer > 0.0:
		return

	var attacks: Array[AttackType] = [AttackType.RANGED_BARRAGE]
	if _current_phase >= BossPhase.PHASE_3:
		attacks.append(AttackType.RANGED_BARRAGE)

	var chosen: AttackType = attacks[randi() % attacks.size()]
	_execute_attack(chosen)


func _execute_attack(attack: AttackType) -> void:
	_is_attacking = true
	_current_action = attack

	match attack:
		AttackType.RANGED_BARRAGE:
			_start_barrage()


func _start_barrage() -> void:
	if _warning_area:
		_warning_area.visible = true
		_warning_area.modulate = Color(1, 0.3, 0.3, 0.5)
		_warning_area.scale = Vector2(5, 5)

	await get_tree().create_timer(0.3).timeout

	if _warning_area:
		_warning_area.visible = false

	if _is_dead:
		return

	if not _target:
		_finish_attack()
		return

	match _current_phase:
		BossPhase.PHASE_1:
			_barrage_spread()
		BossPhase.PHASE_2:
			_barrage_wave()
		BossPhase.PHASE_3:
			_barrage_spiral()

	_finish_attack()


func _barrage_spread() -> void:
	var count: int = barrage_bullet_count
	var base_dir: Vector2 = (_target.global_position - global_position).normalized()
	for i in range(count):
		if _is_dead:
			break
		var angle: float = (i - (count - 1) * 0.5) * 0.2
		var dir: Vector2 = base_dir.rotated(angle)
		_spawn_bullet(dir, Color(1, 0.4, 0.4, 1), 400.0)
		await get_tree().create_timer(0.12).timeout


func _barrage_wave() -> void:
	var count: int = barrage_bullet_count + 1
	var base_dir: Vector2 = (_target.global_position - global_position).normalized()
	for i in range(count):
		if _is_dead:
			break
		var offset: float = sin(i * 0.6) * 0.2
		var dir: Vector2 = base_dir.rotated(offset)
		var hue: float = fmod(i * 0.15, 1.0)
		var color: Color = Color.from_hsv(hue, 0.8, 1.0)
		_spawn_bullet(dir, color, 420.0)
		await get_tree().create_timer(0.1).timeout


func _barrage_spiral() -> void:
	var count: int = barrage_bullet_count + 4
	var base_dir: Vector2 = (_target.global_position - global_position).normalized()
	for i in range(count):
		if _is_dead:
			break
		var angle: float = i * 0.25
		var dir: Vector2 = base_dir.rotated(angle)
		var hue: float = fmod(i * 0.1, 1.0)
		var color: Color = Color.from_hsv(hue, 0.9, 1.0)
		_spawn_bullet(dir, color, 380.0)
		await get_tree().create_timer(0.08).timeout


func _spawn_bullet(dir: Vector2, color: Color, speed: float) -> void:
	var bullet: Bullet = _bullet_scene.instantiate() as Bullet
	bullet.setup(barrage_damage, speed, dir, color, 4.0)
	bullet.global_position = global_position + Vector2(0, -40)
	get_tree().current_scene.add_child(bullet)
	_spawned_bullets.append(bullet)


func _on_contact_hit(body: Node2D) -> void:
	if _is_dead or _contact_timer > 0.0:
		return
	if body is Player:
		_contact_timer = contact_cooldown
		body.take_damage(contact_damage, false)
		EventBus.damage_number_request.emit(int(contact_damage), body.global_position + Vector2(0, -40), false)


func _finish_attack() -> void:
	_is_attacking = false
	_action_timer = action_cooldown * (0.7 if _current_phase >= BossPhase.PHASE_2 else 0.9)


func take_damage(amount: float, is_critical: bool = false) -> void:
	if _is_dead:
		return
	_health_component.take_damage(amount, is_critical)


func apply_knockback(_force: Vector2) -> void:
	pass


func is_knockback_immune() -> bool:
	return true


func _on_health_changed(current: float, maximum: float) -> void:
	EventBus.boss_health_changed.emit(current, maximum)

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

	for bullet in _spawned_bullets:
		if is_instance_valid(bullet):
			bullet.queue_free()
	_spawned_bullets.clear()

	AudioManager.play_explosion()
	GameManager.add_score(500)

	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	await tween.finished

	EventBus.boss_died.emit()
	queue_free()


func set_target(player: Player) -> void:
	_target = player


func on_player_entered() -> void:
	_player_entered = true
