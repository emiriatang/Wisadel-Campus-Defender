extends Label


func _ready() -> void:
	text = "下一关 →"
	var tween: Tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "modulate:a", 0.3, 0.8)
	tween.tween_property(self, "modulate:a", 1.0, 0.8)
