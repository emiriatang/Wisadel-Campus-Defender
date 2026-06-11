class_name AmmoPickup
extends Area2D

@export var ammo_amount: int = 3

var _collected: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_generate_texture()
	_start_glow_animation()

func _generate_texture() -> void:
	var size: int = 16
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var center: Vector2 = Vector2(size * 0.5, size * 0.5)
	for x in range(size):
		for y in range(size):
			var d: float = Vector2(x + 0.5, y + 0.5).distance_to(center)
			if d < 5.0:
				var alpha: float = 1.0
				if d > 3.0:
					alpha = 1.0 - (d - 3.0) / 2.0
				img.set_pixel(x, y, Color(1, 0.9, 0.4, alpha))
	$Sprite2D.texture = ImageTexture.create_from_image(img)

func _start_glow_animation() -> void:
	var tween: Tween = create_tween()
	tween.set_loops()
	tween.tween_property($Sprite2D, "modulate:a", 0.3, 0.4)
	tween.tween_property($Sprite2D, "modulate:a", 1.0, 0.4)

func _on_body_entered(body: Node2D) -> void:
	if _collected:
		return
	if not body.has_method("add_reserve_ammo"):
		return
	body.add_reserve_ammo(ammo_amount)
	_collected = true
	var tween: Tween = create_tween()
	tween.tween_property($Sprite2D, "scale", Vector2(2, 2), 0.15)
	tween.parallel().tween_property($Sprite2D, "modulate:a", 0.0, 0.15)
	tween.tween_callback(queue_free)
