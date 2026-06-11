## BossArenaManager - BOSS战场管理器
## 初始化BOSS战斗：设置玩家-BOSS关联、锁定BGM、监听战斗结果。
class_name BossArenaManager
extends Node2D

var _player: Player
var _boss: Boss


func _ready() -> void:
	# 延迟一帧确保所有节点初始化完成
	await get_tree().process_frame

	_player = _find_player()
	_boss = _find_boss()

	if _player and _boss:
		_boss.set_target(_player)
		_player.suppress_entry_dialogue()

	# 监听BOSS死亡和玩家死亡
	EventBus.boss_died.connect(_on_boss_died)
	EventBus.player_died.connect(_on_player_died)

	# 等待玩家入场动画完成后再激活BOSS
	if _player and _player.is_entry_complete():
		_activate_boss()
	else:
		EventBus.player_entry_complete.connect(_activate_boss)


func _activate_boss() -> void:
	if _player and _boss and not _boss._player_entered:
		_boss.on_player_entered()
		GameManager.set_state(GameManager.GameState.PLAYING)
		AudioManager.play_bgm(AudioManager.BGMType.BOSS)


func _find_player() -> Player:
	var tree: SceneTree = get_tree()
	if tree:
		var players: Array = tree.get_nodes_in_group("player")
		if players.size() > 0:
			return players[0] as Player
	return null


func _find_boss() -> Boss:
	# 直接查找Boss节点
	var boss_node: Node = get_node_or_null("Boss")
	if boss_node == null:
		# 尝试在整个场景中搜索
		var tree: SceneTree = get_tree()
		if tree and tree.current_scene:
			var all_nodes: Array = tree.current_scene.find_children("*", "Boss")
			for node in all_nodes:
				if node is Boss:
					return node as Boss
	return boss_node as Boss


func _on_boss_died() -> void:
	# BOSS死亡 → 触发胜利
	await get_tree().create_timer(1.5).timeout
	EventBus.level_completed.emit()


func _on_player_died() -> void:
	# 玩家在BOSS战中死亡
	pass  # 由HUD处理跳转到game_over
