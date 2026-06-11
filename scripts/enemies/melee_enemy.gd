## MeleeEnemy - 近战小怪
## 支持两种生成模式：
##   RIGHT_FLANK: 从屏幕右侧横向推进 → 向左突进 → 靠近后追踪攻击
##   TOP_DROP:    从屏幕顶部高空掉落 → 自由落体 → 落地后追踪攻击
extends EnemyBase

class_name MeleeEnemy

## 生成模式枚举（与生成器保持一致）
enum SpawnMode {
	RIGHT_FLANK,
	TOP_DROP,
}

var _spawn_mode: SpawnMode = SpawnMode.TOP_DROP


func _ready() -> void:
	super._ready()

	match _spawn_mode:
		SpawnMode.RIGHT_FLANK:
			# 初始速度由生成器设置，直接进入追逐
			_change_state(EnemyState.CHASING)
		SpawnMode.TOP_DROP:
			# 自由落体
			_change_state(EnemyState.FALLING)


func _state_falling(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
		velocity.x = 0.0
		_change_state(EnemyState.CHASING)


func _state_chasing(delta: float) -> void:
	if not _target:
		velocity.x = move_toward(velocity.x, 0.0, 200.0 * delta)
		return

	var direction: Vector2 = (_target.global_position - global_position).normalized()
	velocity.x = direction.x * move_speed

	# 检测是否在攻击范围内
	if global_position.distance_to(_target.global_position) < 40.0 and _attack_timer <= 0.0:
		_change_state(EnemyState.ATTACKING)


func _perform_attack() -> void:
	if _target:
		_target.take_damage(attack_damage, false)
		EventBus.damage_number_request.emit(int(attack_damage), _target.global_position + Vector2(0, -30), false)
		_stun_timer = 0.2


## 设置生成模式（由生成器调用）
func set_spawn_mode(mode: SpawnMode) -> void:
	_spawn_mode = mode
