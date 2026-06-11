extends Node

const SETTINGS_PATH: String = "user://settings.cfg"

var master_volume: float = 0.8
var bgm_enabled: bool = true
var bgm_volume: float = 0.8
var sfx_enabled: bool = true
var sfx_volume: float = 0.8
var brightness: float = 0.5
var resolution_index: int = 2
var fullscreen: bool = false
var quality_index: int = 2

var _resolutions: Array[Vector2i] = [
	Vector2i(960, 540),
	Vector2i(1280, 720),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
]
var _quality_levels: Array[String] = ["Low", "Medium", "High", "Ultra"]

var _brightness_overlay: ColorRect = null

func _ready() -> void:
	_load_settings()
	_ensure_audio_buses()
	_apply_all()

func _ensure_audio_buses() -> void:
	var bgm_idx: int = _find_or_create_bus("BGM")
	var sfx_idx: int = _find_or_create_bus("SFX")
	if AudioManager.has_method("set_audio_buses"):
		AudioManager.set_audio_buses(bgm_idx, sfx_idx)

func _find_or_create_bus(name: String) -> int:
	for i in range(AudioServer.bus_count):
		if AudioServer.get_bus_name(i) == name:
			return i
	AudioServer.add_bus()
	var idx: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, name)
	AudioServer.set_bus_send(idx, "Master")
	return idx

func get_resolutions() -> Array[Vector2i]:
	return _resolutions.duplicate()

func get_quality_levels() -> Array[String]:
	return _quality_levels.duplicate()

func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(master_volume))

func set_bgm_enabled(enabled: bool) -> void:
	bgm_enabled = enabled
	_update_bgm_volume()

func set_bgm_volume(value: float) -> void:
	bgm_volume = clampf(value, 0.0, 1.0)
	_update_bgm_volume()

func set_sfx_enabled(enabled: bool) -> void:
	sfx_enabled = enabled
	_update_sfx_volume()

func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_update_sfx_volume()

func _update_bgm_volume() -> void:
	var bus_idx: int = AudioServer.get_bus_index("BGM")
	var vol: float = bgm_volume if bgm_enabled else 0.0
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(vol))

func _update_sfx_volume() -> void:
	var bus_idx: int = AudioServer.get_bus_index("SFX")
	var vol: float = sfx_volume if sfx_enabled else 0.0
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(vol))

func set_resolution(index: int) -> void:
	resolution_index = clampi(index, 0, _resolutions.size() - 1)
	if not fullscreen and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		var size: Vector2i = _resolutions[resolution_index]
		DisplayServer.window_set_size(size)
		var screen_size: Vector2i = DisplayServer.screen_get_size()
		var pos: Vector2i = (screen_size - size) / 2
		DisplayServer.window_set_position(pos)

func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		await get_tree().process_frame
		var size: Vector2i = _resolutions[resolution_index]
		DisplayServer.window_set_size(size)

func set_quality(index: int) -> void:
	quality_index = clampi(index, 0, _quality_levels.size() - 1)
	# 2D项目：画质影响窗口缩放因子
	var scale_factors: Array[float] = [0.5, 0.75, 1.0, 1.5]
	var factor: float = scale_factors[quality_index]
	var rid: RID = get_viewport().get_viewport_rid()
	if rid.is_valid():
		RenderingServer.viewport_set_scaling_3d_scale(rid, factor)
		RenderingServer.viewport_set_msaa_3d(rid, quality_index)

func set_brightness(value: float) -> void:
	brightness = clampf(value, 0.0, 1.0)
	_update_brightness()

func _update_brightness() -> void:
	var root: Window = get_tree().root
	if _brightness_overlay and is_instance_valid(_brightness_overlay):
		_brightness_overlay.queue_free()
	_brightness_overlay = ColorRect.new()
	_brightness_overlay.name = "_BrightnessOverlay"
	_brightness_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_brightness_overlay.z_index = -100   # 置于所有UI之后
	_brightness_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var alpha: float = maxf(0.0, (0.5 - brightness) * 2.0 * 0.5)
	_brightness_overlay.color = Color(0, 0, 0, alpha)
	_brightness_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.call_deferred("add_child", _brightness_overlay)

func reset_defaults() -> void:
	master_volume = 0.8
	bgm_enabled = true
	bgm_volume = 0.8
	sfx_enabled = true
	sfx_volume = 0.8
	brightness = 0.5
	resolution_index = 2
	fullscreen = false
	quality_index = 2
	_apply_all()

func save_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "bgm_enabled", bgm_enabled)
	cfg.set_value("audio", "bgm_volume", bgm_volume)
	cfg.set_value("audio", "sfx_enabled", sfx_enabled)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("video", "brightness", brightness)
	cfg.set_value("video", "resolution_index", resolution_index)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("video", "quality_index", quality_index)
	cfg.save(SETTINGS_PATH)

func _load_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	master_volume = cfg.get_value("audio", "master_volume", 0.8)
	bgm_enabled = cfg.get_value("audio", "bgm_enabled", true)
	bgm_volume = cfg.get_value("audio", "bgm_volume", 0.8)
	sfx_enabled = cfg.get_value("audio", "sfx_enabled", true)
	sfx_volume = cfg.get_value("audio", "sfx_volume", 0.8)
	brightness = cfg.get_value("video", "brightness", 0.5)
	resolution_index = cfg.get_value("video", "resolution_index", 2)
	fullscreen = cfg.get_value("video", "fullscreen", false)
	quality_index = cfg.get_value("video", "quality_index", 2)

func _apply_all() -> void:
	set_master_volume(master_volume)
	set_bgm_volume(bgm_volume)
	set_sfx_volume(sfx_volume)
	_update_bgm_volume()
	_update_sfx_volume()
	# 视频设置延迟一帧执行（避免autoload init时viewport未就绪）
	call_deferred("_apply_video_settings")

func _apply_video_settings() -> void:
	set_brightness(brightness)
	set_resolution(resolution_index)
	set_fullscreen(fullscreen)
	set_quality(quality_index)
