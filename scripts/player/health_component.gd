## HealthComponent - 血量组件
## 可复用的血量管理系统。挂在任何需要血量的节点上。
class_name HealthComponent
extends Node

## 血量变化信号 [param current_health: float, param max_health: float]
signal health_changed(current_health: float, max_health: float)

## 死亡信号
signal died

## 受到伤害信号 [param damage: float, param is_critical: bool]
signal damage_taken(damage: float, is_critical: bool)

@export var max_health: float = 100.0
@export var is_invincible: bool = false

var current_health: float = 0.0

## 临时无敌时间（秒）受击后短暂无敌
@export var invincibility_duration: float = 0.5

var _invincibility_timer: float = 0.0


func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)


func _process(delta: float) -> void:
	if _invincibility_timer > 0.0:
		_invincibility_timer -= delta


## 受到伤害 [param amount: float, param is_critical: bool]
func take_damage(amount: float, is_critical: bool = false) -> void:
	if is_invincible or _invincibility_timer > 0.0 or current_health <= 0.0:
		return

	current_health = clampf(current_health - amount, 0.0, max_health)
	damage_taken.emit(amount, is_critical)
	health_changed.emit(current_health, max_health)

	_invincibility_timer = invincibility_duration

	if current_health <= 0.0:
		died.emit()


## 回复血量 [param amount: float]
func heal(amount: float) -> void:
	if current_health <= 0.0:
		return

	current_health = clampf(current_health + amount, 0.0, max_health)
	health_changed.emit(current_health, max_health)


## 重置血量
func reset() -> void:
	current_health = max_health
	_invincibility_timer = 0.0
	health_changed.emit(current_health, max_health)


## 获取血量百分比 [0.0 - 1.0]
func get_health_percent() -> float:
	return current_health / max_health if max_health > 0.0 else 0.0


## 是否处于无敌状态
func is_invincible_now() -> bool:
	return is_invincible or _invincibility_timer > 0.0
