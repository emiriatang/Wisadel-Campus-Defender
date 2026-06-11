class_name SettingsPanel
extends Control

@onready var _master_slider: HSlider = $Panel/MC/ScrollContainer/VBoxContainer/AudioContainer/MasterContainer/MasterSlider
@onready var _master_label: Label = $Panel/MC/ScrollContainer/VBoxContainer/AudioContainer/MasterContainer/MasterValueLabel
@onready var _bgm_toggle: CheckButton = $Panel/MC/ScrollContainer/VBoxContainer/AudioContainer/BGMContainer/BGMToggle
@onready var _bgm_slider: HSlider = $Panel/MC/ScrollContainer/VBoxContainer/AudioContainer/BGMContainer/BGMSlider
@onready var _bgm_label: Label = $Panel/MC/ScrollContainer/VBoxContainer/AudioContainer/BGMContainer/BGMValueLabel
@onready var _sfx_toggle: CheckButton = $Panel/MC/ScrollContainer/VBoxContainer/AudioContainer/SFXContainer/SFXToggle
@onready var _sfx_slider: HSlider = $Panel/MC/ScrollContainer/VBoxContainer/AudioContainer/SFXContainer/SFXSlider
@onready var _sfx_label: Label = $Panel/MC/ScrollContainer/VBoxContainer/AudioContainer/SFXContainer/SFXValueLabel
@onready var _brightness_slider: HSlider = $Panel/MC/ScrollContainer/VBoxContainer/VideoContainer/BrightnessContainer/BrightnessSlider
@onready var _brightness_label: Label = $Panel/MC/ScrollContainer/VBoxContainer/VideoContainer/BrightnessContainer/BrightnessValueLabel
@onready var _resolution_option: OptionButton = $Panel/MC/ScrollContainer/VBoxContainer/VideoContainer/ResolutionContainer/ResolutionOption
@onready var _fullscreen_toggle: CheckButton = $Panel/MC/ScrollContainer/VBoxContainer/VideoContainer/FullscreenContainer/FullscreenToggle
@onready var _quality_option: OptionButton = $Panel/MC/ScrollContainer/VBoxContainer/VideoContainer/QualityContainer/QualityOption
@onready var _close_button: Button = $Panel/MC/ScrollContainer/VBoxContainer/ButtonContainer/CloseButton
@onready var _reset_button: Button = $Panel/MC/ScrollContainer/VBoxContainer/ButtonContainer/ResetButton
@onready var _back_to_title_button: Button = $Panel/MC/ScrollContainer/VBoxContainer/ButtonContainer/BackToTitleButton

func _ready() -> void:
	_init_controls()
	_connect_signals()


func _init_controls() -> void:
	_master_slider.value = SettingsManager.master_volume
	_master_label.text = "%d%%" % (SettingsManager.master_volume * 100)
	_bgm_toggle.button_pressed = SettingsManager.bgm_enabled
	_bgm_slider.value = SettingsManager.bgm_volume
	_bgm_slider.editable = SettingsManager.bgm_enabled
	_bgm_label.text = "%d%%" % (SettingsManager.bgm_volume * 100)
	_sfx_toggle.button_pressed = SettingsManager.sfx_enabled
	_sfx_slider.value = SettingsManager.sfx_volume
	_sfx_slider.editable = SettingsManager.sfx_enabled
	_sfx_label.text = "%d%%" % (SettingsManager.sfx_volume * 100)
	_brightness_slider.value = SettingsManager.brightness
	_brightness_label.text = "%d%%" % (SettingsManager.brightness * 100)
	_resolution_option.clear()
	var resolutions: Array[Vector2i] = SettingsManager.get_resolutions()
	for i in resolutions.size():
		var res: Vector2i = resolutions[i]
		_resolution_option.add_item("%dx%d" % [res.x, res.y], i)
	_resolution_option.select(SettingsManager.resolution_index)
	_fullscreen_toggle.button_pressed = SettingsManager.fullscreen
	_quality_option.clear()
	var qualities: Array[String] = SettingsManager.get_quality_levels()
	for i in qualities.size():
		_quality_option.add_item(qualities[i], i)
	_quality_option.select(SettingsManager.quality_index)

func _connect_signals() -> void:
	_master_slider.value_changed.connect(_on_master_changed)

	_bgm_toggle.toggled.connect(_on_bgm_toggled)
	_bgm_slider.value_changed.connect(_on_bgm_volume_changed)

	_sfx_toggle.toggled.connect(_on_sfx_toggled)
	_sfx_slider.value_changed.connect(_on_sfx_volume_changed)

	_brightness_slider.value_changed.connect(_on_brightness_changed)

	_resolution_option.item_selected.connect(_on_resolution_selected)
	_fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	_quality_option.item_selected.connect(_on_quality_selected)

	_close_button.pressed.connect(_on_close_pressed)
	_reset_button.pressed.connect(_on_reset_pressed)
	_back_to_title_button.pressed.connect(_on_back_to_title_pressed)

func _on_master_changed(_value: float) -> void:
	var val: float = _master_slider.value
	SettingsManager.set_master_volume(val)
	_master_label.text = "%d%%" % (val * 100)

func _on_bgm_toggled(enabled: bool) -> void:
	SettingsManager.set_bgm_enabled(enabled)
	_bgm_slider.editable = enabled

func _on_bgm_volume_changed(_value: float = 0.0) -> void:
	var val: float = _bgm_slider.value
	SettingsManager.set_bgm_volume(val)
	_bgm_label.text = "%d%%" % (val * 100)

func _on_sfx_toggled(enabled: bool) -> void:
	SettingsManager.set_sfx_enabled(enabled)
	_sfx_slider.editable = enabled

func _on_sfx_volume_changed(_value: float = 0.0) -> void:
	var val: float = _sfx_slider.value
	SettingsManager.set_sfx_volume(val)
	_sfx_label.text = "%d%%" % (val * 100)

func _on_brightness_changed(_value: float = 0.0) -> void:
	var val: float = _brightness_slider.value
	SettingsManager.set_brightness(val)
	_brightness_label.text = "%d%%" % (val * 100)

func _on_resolution_selected(index: int) -> void:
	SettingsManager.set_resolution(index)

func _on_fullscreen_toggled(enabled: bool) -> void:
	SettingsManager.set_fullscreen(enabled)

func _on_quality_selected(index: int) -> void:
	SettingsManager.set_quality(index)

func _on_reset_pressed() -> void:
	SettingsManager.reset_defaults()
	_init_controls()

func _on_back_to_title_pressed() -> void:
	SettingsManager.save_settings()
	GlobalUI.close_settings()
	GameManager.reset_boss_hp_multiplier()
	GameManager.reset()
	get_tree().change_scene_to_file("res://scene/ui/main_menu.tscn")


func _on_close_pressed() -> void:
	SettingsManager.save_settings()
	GlobalUI.close_settings()

func _exit_tree() -> void:
	SettingsManager.save_settings()
