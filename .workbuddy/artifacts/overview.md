# 横版卷轴2D动作游戏 - 项目概览

## 项目信息
- **引擎**: Godot 4.6 (Forward+)
- **类型**: 横版卷轴2D休闲闯关
- **主场景**: `scene/levels/main_level.tscn`
- **分辨率**: 1152x648 (16:9)

## 已完成功能

### 1. Autoload 单例系统
| 文件 | 功能 |
|------|------|
| `scripts/autoload/event_bus.gd` | 全局事件总线 - 信号驱动跨系统通信 |
| `scripts/autoload/game_manager.gd` | 游戏状态管理 - 分数、击杀数、游戏阶段 |
| `scripts/autoload/audio_manager.gd` | 音频管理 - BGM切换、SFX播放 |

### 2. 玩家系统
| 文件 | 功能 |
|------|------|
| `scripts/player/player.gd` | 主控制器 - 自动冲刺+微调移动+双模式攻击 |
| `scripts/player/health_component.gd` | 血量组件 - 可复用的受击/死亡/无敌系统 |
| `scene/player.tscn` | 玩家场景 - CharacterBody2D +动画+近战/远程切换 |

**操作方式:**
- 自动向右冲刺 (速度300px/s)
- W/S或↑↓键上下微调 (±120px范围)
- 鼠标左键: 近战挥刀 (伤害15,冷却0.35s)
- 鼠标右键: 远程射击 (伤害20,冷却0.5s)
- 攻击模式切换带0.25s动画过渡

### 3. 武器系统
| 文件 | 功能 |
|------|------|
| `scripts/weapons/bullet.gd` | 子弹脚本 - 直线飞行+碰撞检测+击退 |
| `scene/weapons/bullet.tscn` | 子弹场景 - Area2D(浮游炮.png精灵) |

### 4. 敌人系统
| 文件 | 功能 |
|------|------|
| `scripts/enemies/enemy_base.gd` | 敌人基类 - 状态机(IDLE/FALLING/CHASING/ATTACKING/KNOCKED_BACK/DEAD) |
| `scripts/enemies/melee_enemy.gd` | 近战小怪 - 树上掉落→追踪→近身攻击 (源石虫.png) |
| `scripts/enemies/boss.gd` | BOSS控制器 - 3种技能+3阶段AI+预警系统 |
| `scripts/enemies/enemy_spawner.gd` | 生成器 - 挂在树上随机触发掉落 |

**BOSS技能:**
1. 远程弹幕 - 多方向子弹扇形散射 (伤害15)
2. 近战挥击 - 近距离范围攻击 (伤害25)
3. 范围冲击 - 大范围AOE (伤害30, 200px范围)

**BOSS阶段:** Phase1(66%+HP) → Phase2(33-66%) → Phase3(<33%)

### 5. 世界系统
| 文件 | 功能 |
|------|------|
| `scripts/world/tree_spawner.gd` | 树木生成器 - 道路两侧无限滚动生成 |
| `scripts/world/level_manager.gd` | 关卡管理 - 普通→BOSS场景淡入淡出切换 |
| `scripts/world/boss_arena_manager.gd` | BOSS战场管理 - 初始化战斗+监听胜负 |
| `scene/world/tree.tscn` | 树木场景 - StaticBody2D+EnemySpawner |

### 6. UI系统
| 文件 | 功能 |
|------|------|
| `scripts/ui/hud.gd` | 游戏HUD - 血量条+BOSS血条+分数+攻击模式指示器 |
| `scripts/ui/damage_number.gd` | 伤害数字 - 上漂+渐隐+暴击特效 |
| `scripts/ui/damage_number_spawner.gd` | 伤害数字生成器 - 监听EventBus |
| `scripts/ui/game_over_screen.gd` | 游戏结束 - 结算分数+重新开始 |
| `scripts/ui/victory_screen.gd` | 胜利界面 - 通关动画+结算 |

### 7. 场景结构
```
scene/
├── player.tscn              # 玩家角色
├── levels/
│   ├── main_level.tscn      # 主关卡(自动滚动+树木生成+BOSS触发)
│   └── boss_arena.tscn      # BOSS战场(左墙锁定+专属战斗)
├── enemies/
│   ├── melee_enemy.tscn     # 小怪
│   └── boss.tscn            # BOSS
├── weapons/
│   └── bullet.tscn          # 子弹
├── world/
│   └── tree.tscn            # 树木(装饰+敌人生成)
└── ui/
    ├── hud.tscn             # 主HUD
    ├── game_over.tscn       # 游戏结束
    ├── victory.tscn         # 胜利
    └── damage_number.tscn   # 伤害数字
```

## 信号系统 (EventBus)
```gdscript
player_died()                          # 玩家死亡
player_health_changed(current, max)    # 玩家血量变化
enemy_killed(type, position)           # 敌人被击杀
score_changed(new_score)               # 分数变化
level_completed                        # 关卡完成
boss_spawned(boss_node)                # BOSS生成
boss_died()                            # BOSS死亡
boss_health_changed(current, max)      # BOSS血量变化
attack_mode_changed(mode)              # 攻击模式切换
damage_number_request(amount, pos, crit) # 伤害数字
scene_transition_request(target)       # 场景切换请求
```

## 游戏流程
1. **普通关卡**: 玩家从左侧出发→自动向右冲刺→树木随机生成小怪→清理小怪
2. **场景切换**: 到达关卡终点(5000px)→淡入淡出→加载BOSS战场
3. **BOSS战**: 左侧墙壁锁定→切换BOSS BGM→3阶段战斗→击败BOSS
4. **通关**: BOSS死亡→触发胜利动画→显示结算界面

## 音效资源 (已集成)
- BGM: 3首 (普通关卡/BOSS战/胜利)
- SFX: 挥刀、枪声、爆炸、怪物受伤/死亡、装弹等

## 后续优化建议
1. 在Godot编辑器中打开项目，让引擎重新生成所有UID
2. 在编辑器中调整参数数值 (伤害/速度/冷却等) 到理想手感
3. 添加挥刀动画帧和枪击动画帧到W.png精灵表
4. 添加Particles2D粒子特效节点(刀光/爆炸/血迹)
5. 为BOSS战添加专属背景图
6. 添加更多音效(受伤/冲刺)
7. 实现鼠标拖拽微调(当前仅支持键盘方向键)
