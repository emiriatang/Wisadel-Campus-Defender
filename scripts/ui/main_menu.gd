class_name MainMenu
extends Control

@onready var _start_button: Button = $CenterContainer/VBoxContainer/StartButton
@onready var _settings_button: Button = $CenterContainer/VBoxContainer/SettingsButton
@onready var _quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

func _ready() -> void:
	GameManager.set_state(GameManager.GameState.PLAYING)
	AudioManager.play_bgm(AudioManager.BGMType.NORMAL)
	GlobalUI.set_credits_mode(false)

	_start_button.pressed.connect(_on_start_pressed)
	_settings_button.pressed.connect(_on_settings_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)

func _on_start_pressed() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file("res://scene/levels/main_level.tscn")

func _on_settings_pressed() -> void:
	GlobalUI.open_settings()

func _on_quit_pressed() -> void:
	get_tree().quit()
