extends Node

var _settings_panel: Control = null
var _settings_scene: PackedScene = preload("res://scene/ui/settings_panel.tscn")
var _credits_mode: bool = false
var _settings_open: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _credits_mode:
			_credits_mode = false
			get_tree().change_scene_to_file("res://scene/ui/main_menu.tscn")
		elif _settings_open:
			close_settings()
		else:
			open_settings()
		get_viewport().set_input_as_handled()

func open_settings() -> void:
	if _settings_open:
		return
	_settings_panel = _settings_scene.instantiate()
	_settings_panel.tree_exited.connect(_on_settings_closed)
	get_tree().current_scene.add_child(_settings_panel)
	_settings_open = true

func close_settings() -> void:
	if _settings_panel:
		_settings_panel.queue_free()
	_settings_open = false

func _on_settings_closed() -> void:
	_settings_open = false

func is_settings_open() -> bool:
	return _settings_open

func set_credits_mode(enabled: bool) -> void:
	_credits_mode = enabled
