class_name LightsaberEffect
extends Node2D

@export var blade_color: Color = Color(0.0, 1.0, 0.8, 1.0)
@export var arc_radius: float = 45.0
@export var arc_width: float = 5.0
@export var effect_duration: float = 0.2

var _timer: float = 0.0

const ARC_ANGLE: float = PI * 2.0 / 3.0


func _ready() -> void:
	_timer = effect_duration


func _process(delta: float) -> void:
	if _timer > 0.0:
		_timer -= delta
		queue_redraw()
	else:
		queue_free()


func _draw() -> void:
	var progress: float = clampf(_timer / effect_duration, 0.0, 1.0)
	if progress <= 0.01:
		return

	var color: Color = blade_color
	color.a = clampf(progress * 1.5, 0.0, 1.0)

	var half_arc: float = ARC_ANGLE * 0.5
	var start_angle: float = -half_arc
	var end_angle: float = half_arc
	var segments: int = 20
	var radius: float = arc_radius * (0.6 + 0.4 * progress)

	# 外层发光
	var glow: Color = color
	glow.a *= 0.3
	draw_arc(Vector2.ZERO, radius * 1.15, start_angle, end_angle, segments, glow, arc_width * 3.0, false)

	# 主刃
	draw_arc(Vector2.ZERO, radius, start_angle, end_angle, segments, color, arc_width, false)

	# 内芯高亮
	var core: Color = Color.WHITE
	core.a = color.a * 0.6
	draw_arc(Vector2.ZERO, radius * 0.85, start_angle, end_angle, segments, core, arc_width * 0.4, false)
