## EventBus - 全局事件总线
## 所有跨场景、跨系统的通信都通过此单例的信号完成。
extends Node

## 玩家死亡
signal player_died

## 玩家血量变化 [param current_health: float, param max_health: float]
signal player_health_changed(current_health: float, max_health: float)

## 敌人被击杀 [param enemy_type: String, param position: Vector2]
signal enemy_killed(enemy_type: String, position: Vector2)

## 分数变化 [param new_score: int]
signal score_changed(new_score: int)

## 关卡完成
signal level_completed

## BOSS已生成 [param boss_node: Node]
signal boss_spawned(boss_node: Node)

## BOSS死亡
signal boss_died

## BOSS血量变化 [param current_health: float, param max_health: float]
signal boss_health_changed(current_health: float, max_health: float)

## 攻击模式切换 [param mode: String] - "melee" 或 "ranged"
signal attack_mode_changed(mode: String)

## 弹药变化 [param current_ammo: int, param magazine_size: int]
signal player_ammo_changed(current_ammo: int, magazine_size: int)

## 换弹状态 [param is_reloading: bool]
signal player_reload_state_changed(is_reloading: bool)

## 伤害数字显示 [param amount: int, param position: Vector2, param is_critical: bool]
signal damage_number_request(amount: int, position: Vector2, is_critical: bool)

## 场景过渡请求 [param target_scene: String]
signal scene_transition_request(target_scene: String)
