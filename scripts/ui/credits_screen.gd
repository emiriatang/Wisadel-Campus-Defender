class_name CreditsScreen
extends Control

@onready var _scroll_container: ScrollContainer = $ScrollContainer
@onready var _credits_vbox: VBoxContainer = $ScrollContainer/CreditsVBox
@onready var _thanks_label: Label = $ScrollContainer/CreditsVBox/ThanksLabel
@onready var _credits_container: VBoxContainer = $ScrollContainer/CreditsVBox/CreditsContainer
@onready var _skip_label: Label = $SkipLabel

var _credits_data: Array[Dictionary] = [
	{"role": "文本制作", "name": "豆包"},
	{"role": "文本制作", "name": "我"},
	{"role": "文本制作", "name": "I"},
	{"role": "文本制作", "name": "me"},
	{"role": "文本制作", "name": "私"},
	{"role": "素材绘制", "name": "我"},
	{"role": "素材绘制", "name": "豆包"},
	{"role": "素材绘制", "name": "ChatGPT"},
	{"role": "程序开发", "name": "DeepSeek"},
	{"role": "程序开发", "name": "我"},
	{"role": "程序开发", "name": "ChatGPT"},
	{"role": "游戏策划", "name": "我"},
	{"role": "游戏策划", "name": "豆包"},
	{"role": "关卡设计", "name": "我"},
	{"role": "音效制作", "name": "豆包"},
	{"role": "音效制作", "name": "DeepSeek"},
	{"role": "测试", "name": "我"},
	{"role": "测试", "name": "ChatGPT"},
	{"role": "特别鸣谢", "name": "豆包"},
	{"role": "特别鸣谢", "name": "ChatGPT"},
	{"role": "特别鸣谢", "name": "DeepSeek"},
]

func _ready() -> void:
	AudioManager.play_bgm(AudioManager.BGMType.VICTORY)
	GlobalUI.set_credits_mode(true)
	_skip_label.text = "按 ESC 跳过"

	var final_score: int = GameManager.get_score()
	var final_kills: int = GameManager.get_kill_count()
	if final_kills > 0:
		_thanks_label.text = "感谢游玩！\n最终得分: %d  |  击杀数: %d" % [final_score, final_kills]
	else:
		_thanks_label.text = "感谢游玩！"

	_shuffle_and_display()
	# 等两帧让动态添加的节点完成布局
	await get_tree().process_frame
	await get_tree().process_frame
	_start_scroll()

func _shuffle_and_display() -> void:
	_credits_data.shuffle()
	for entry in _credits_data:
		var hbox: HBoxContainer = HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.add_theme_constant_override("separation", 16)

		var role_label: Label = Label.new()
		role_label.text = entry["role"]
		role_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		role_label.add_theme_font_size_override("font_size", 22)
		role_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
		role_label.custom_minimum_size = Vector2(180, 40)

		var name_label: Label = Label.new()
		name_label.text = entry["name"]
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_label.add_theme_font_size_override("font_size", 22)
		name_label.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		name_label.custom_minimum_size = Vector2(140, 40)

		hbox.add_child(role_label)
		hbox.add_child(name_label)
		hbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_credits_container.add_child(hbox)

func _start_scroll() -> void:
	_scroll_container.scroll_vertical = 0
	var content_h: float = _credits_vbox.size.y
	var view_h: float = _scroll_container.size.y
	var total: float = maxf(content_h - view_h, 1.0)
	var duration: float = maxf(total / 35.0, 12.0)

	var tween: Tween = create_tween()
	tween.tween_property(_scroll_container, "scroll_vertical", int(total), duration)
	tween.tween_callback(_on_scroll_finished)

func _on_scroll_finished() -> void:
	await get_tree().create_timer(1.5).timeout
	GlobalUI.set_credits_mode(false)
	GameManager.reset()
	get_tree().change_scene_to_file("res://scene/ui/main_menu.tscn")
