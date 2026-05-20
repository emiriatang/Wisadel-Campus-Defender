## MeleeEnemy - 近战小怪
## 从树上掉落，落地后追踪玩家并发起近战攻击。
extends EnemyBase

class_name MeleeEnemy

## 掉落时的初始Y速度
@export var fall_speed: float = 300.0


func _ready() -> void:
	super._ready()
	# 从树上掉落初始状态
	velocity.y = fall_speed
	velocity.x = -50.0  # 向左下落
	_change_state(EnemyState.FALLING)


func _state_falling(delta: float) -> void:
	velocity.y += 980.0 * delta
	if is_on_floor():
		velocity.y = 0.0
		velocity.x = 0.0
		_change_state(EnemyState.CHASING)


func _perform_attack() -> void:
	if _target:
		_target.take_damage(attack_damage, false)
		EventBus.damage_number_request.emit(int(attack_damage), _target.global_position + Vector2(0, -30), false)

		# 小怪攻击后短暂硬直
		_stun_timer = 0.2
