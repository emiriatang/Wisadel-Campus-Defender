## DamageNumberSpawner - 伤害数字生成器
## 监听EventBus的damage_number_request信号，在指定位置生成伤害数字。
extends Node

## 伤害数字场景
var _damage_number_scene: PackedScene = preload("res://scene/ui/damage_number.tscn")


func _ready() -> void:
	EventBus.damage_number_request.connect(_on_damage_number_request)


func _on_damage_number_request(amount: int, position: Vector2, is_critical: bool) -> void:
	var dn: DamageNumber = _damage_number_scene.instantiate() as DamageNumber
	dn.setup(amount, is_critical)
	dn.global_position = position
	add_child(dn)
