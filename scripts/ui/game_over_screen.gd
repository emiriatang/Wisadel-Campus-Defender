## GameOverScreen - 游戏结束界面
## 显示最终得分和击杀数，提供重新开始和退出选项。
class_name GameOverScreen
extends Control

@onready var _score_label: Label = $CenterContainer/VBoxContainer/ScoreLabel
@onready var _kill_label: Label = $CenterContainer/VBoxContainer/KillLabel

func _ready() -> void:
	_score_label.text = "Final Score: %d" % GameManager.get_score()
	_kill_label.text = "Enemies Defeated: %d" % GameManager.get_kill_count()

	AudioManager.play_bgm(AudioManager.BGMType.NORMAL)


func _on_restart_pressed() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file("res://scene/levels/main_level.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
