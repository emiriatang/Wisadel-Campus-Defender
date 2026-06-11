## VictoryScreen - 通关胜利界面
## 显示击败BOSS的结算信息。
class_name VictoryScreen
extends Control

@onready var _score_label: Label = $CenterContainer/VBoxContainer/ScoreLabel
@onready var _kill_label: Label = $CenterContainer/VBoxContainer/KillLabel
@onready var _title_label: Label = $CenterContainer/VBoxContainer/TitleLabel

func _ready() -> void:
	_score_label.text = "Final Score: %d" % GameManager.get_score()
	_kill_label.text = "Enemies Defeated: %d" % GameManager.get_kill_count()

	AudioManager.play_bgm(AudioManager.BGMType.VICTORY)

	# 标题动画
	if _title_label:
		var tween: Tween = create_tween()
		tween.set_loops()
		tween.tween_property(_title_label, "modulate:a", 0.3, 0.8)
		tween.tween_property(_title_label, "modulate:a", 1.0, 0.8)

	# 显示3秒后自动跳转致谢
	await get_tree().create_timer(3.0).timeout
	if is_instance_valid(self):
		_on_credits_pressed()


func _on_restart_pressed() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file("res://scene/levels/main_level.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_credits_pressed() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file("res://scene/ui/credits_screen.tscn")
