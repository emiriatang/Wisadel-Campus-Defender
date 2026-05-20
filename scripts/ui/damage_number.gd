## DamageNumber - 伤害数字飘字
## 在指定位置显示伤害数字，带有上漂和渐隐动画。
class_name DamageNumber
extends Label

## 上漂速度（像素/秒）
@export var float_speed: float = 30.0

## 持续时间（秒）
@export var duration: float = 0.8

var _elapsed: float = 0.0


func _ready() -> void:
	position -= size * 0.5
	# 随机水平偏移
	position.x += randf_range(-10.0, 10.0)

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 40.0, duration).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, duration).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.3).set_delay(0.1)
	tween.chain().tween_callback(queue_free)


## 设置显示内容
func setup(amount: int, is_critical: bool) -> void:
	text = str(amount)
	if is_critical:
		text = str(amount) + "!"
		add_theme_color_override("font_color", Color.RED)
		add_theme_font_size_override("font_size", 28)
		scale = Vector2(1.3, 1.3)
	else:
		add_theme_color_override("font_color", Color.WHITE)
		add_theme_font_size_override("font_size", 20)
