## Bullet - 子弹/投射物
## Area2D，直线飞行，碰到敌人造成伤害后销毁。
class_name Bullet
extends Area2D

## 子弹伤害
var _damage: float = 20.0

## 飞行速度
var _speed: float = 800.0

## 飞行方向
var _direction: Vector2 = Vector2.RIGHT

## 最大飞行距离（超出后自动销毁）
@export var max_range: float = 800.0

var _traveled_distance: float = 0.0
var _hit_list: Array[Node] = []


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func setup(damage: float, speed: float, direction: Vector2) -> void:
	_damage = damage
	_speed = speed
	_direction = direction.normalized()


func _physics_process(delta: float) -> void:
	position += _direction * _speed * delta
	_traveled_distance += _speed * delta

	if _traveled_distance > max_range:
		_destroy()


func _on_body_entered(body: Node2D) -> void:
	if body in _hit_list:
		return
	_hit_list.append(body)

	if body.has_method("take_damage"):
		var is_critical: bool = randf() < 0.15
		var final_damage: float = _damage * 2.0 if is_critical else _damage
		body.take_damage(final_damage, is_critical)

		# 击退
		if body.has_method("apply_knockback"):
			body.apply_knockback(_direction * 200.0)

		# 伤害数字
		EventBus.damage_number_request.emit(int(final_damage), global_position, is_critical)

		# 播放命中音效
		AudioManager.play_monster_hit()

	_destroy()


func _on_area_entered(area: Area2D) -> void:
	pass  # 预留扩展


func _destroy() -> void:
	queue_free()
