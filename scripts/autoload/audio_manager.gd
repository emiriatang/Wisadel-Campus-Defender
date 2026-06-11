## AudioManager - 音频管理器
## 管理BGM切换和音效播放。所有音频通过此单例统一控制。
extends Node

## BGM类型枚举
enum BGMType {
	NORMAL,   ## 普通关卡BGM
	BOSS,     ## BOSS战BGM
	VICTORY,  ## 胜利BGM
}

var _bgm_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []

## 预加载音频资源
var _sfx_sword: AudioStream = preload("res://resources/audio/Cowboy_Secret.wav")
var _sfx_gunshot: AudioStream = preload("res://resources/audio/Cowboy_gunshot.wav")
var _sfx_explosion: AudioStream = preload("res://resources/audio/cowboy_explosion.wav")
var _sfx_monster_hit: AudioStream = preload("res://resources/audio/cowboy_monsterhit.wav")
var _sfx_monster_die: AudioStream = preload("res://resources/audio/cowboy_monsterdie.wav")
var _sfx_powerup: AudioStream = preload("res://resources/audio/cowboy_powerup.wav")
var _sfx_gunload: AudioStream = preload("res://resources/audio/cowboy_gunload.wav")
var _sfx_talk: AudioStream = preload("res://resources/audio/talk.wav")

var _bgm_normal: AudioStream = preload("res://resources/audio/1-27 Journey of the Prairie King (Overworld).mp3")
var _bgm_boss: AudioStream = preload("res://resources/audio/1-29 Journey of the Prairie King (Final Boss & Ending).mp3")
var _bgm_victory: AudioStream = preload("res://resources/audio/1-29 Journey of the Prairie King (Final Boss & Ending).mp3")

var _current_bgm: BGMType = BGMType.NORMAL
var _bgm_bus_idx: int = -1
var _sfx_bus_idx: int = -1


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = &"Master"
	add_child(_bgm_player)
	_start_bgm(BGMType.NORMAL)


func set_audio_buses(bgm_idx: int, sfx_idx: int) -> void:
	_bgm_bus_idx = bgm_idx
	_sfx_bus_idx = sfx_idx
	if _bgm_player:
		_bgm_player.bus = &"BGM"
	for player: AudioStreamPlayer in _sfx_players:
		player.bus = &"SFX"


## 播放指定BGM
func play_bgm(bgm_type: BGMType) -> void:
	if _current_bgm == bgm_type:
		return
	_current_bgm = bgm_type
	_start_bgm(bgm_type)


func _start_bgm(bgm_type: BGMType) -> void:
	var stream: AudioStream
	match bgm_type:
		BGMType.NORMAL:
			stream = _bgm_normal
		BGMType.BOSS:
			stream = _bgm_boss
		BGMType.VICTORY:
			stream = _bgm_victory
		_:
			stream = _bgm_normal

	_bgm_player.stream = stream
	_bgm_player.play()


## 播放音效 [param sfx: AudioStream, param volume_db: float]
func play_sfx(sfx: AudioStream, volume_db: float = 0.0) -> void:
	var player: AudioStreamPlayer = _get_free_sfx_player()
	player.stream = sfx
	player.volume_db = volume_db
	player.play()


## 快速播放预设音效
func play_sword() -> void:
	play_sfx(_sfx_sword, -5.0)

func play_gunshot() -> void:
	play_sfx(_sfx_gunshot, 0.0)

func play_explosion() -> void:
	play_sfx(_sfx_explosion, -3.0)

func play_monster_hit() -> void:
	play_sfx(_sfx_monster_hit, -5.0)

func play_monster_die() -> void:
	play_sfx(_sfx_monster_die, -5.0)

func play_gunload() -> void:
	play_sfx(_sfx_gunload, -5.0)

func play_talk() -> void:
	play_sfx(_sfx_talk, 0.0)


func _get_free_sfx_player() -> AudioStreamPlayer:
	for player: AudioStreamPlayer in _sfx_players:
		if not player.playing:
			return player

	var new_player: AudioStreamPlayer = AudioStreamPlayer.new()
	new_player.bus = &"SFX"
	add_child(new_player)
	_sfx_players.append(new_player)
	return new_player
