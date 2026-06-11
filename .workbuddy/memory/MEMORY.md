# 项目记忆

## 项目概况
- **项目名**: stick man (横版卷轴2D动作游戏)
- **引擎**: Godot 4.6 (Forward+)
- **路径**: D:\godot项目\stick-man
- **编码风格**: GDScript 2.0, 严格静态类型, 信号驱动架构
- **画风**: 非像素风, 简约2D风格

## 架构约定
- 所有跨系统通信通过 EventBus Autoload 的信号实现
- 可复用组件独立为节点 (HealthComponent)
- 敌人使用状态机模式 (EnemyState枚举)
- 场景切换使用 LevelManager 的淡入淡出过渡
- 音频通过 AudioManager 统一管理
- **设置面板 ESC 处理统一由 GlobalUI._unhandled_input 管理**（2026-06-11修复：防止 SettingsPanel._input 与 GlobalUI 冲突导致 toggle 死循环）
- **游戏结束流程**：玩家死亡/BOSS死亡 → 直接跳致谢页（跳过 game_over/victory 中间页）
- **BOSS击退免疫**：Player 在 `_on_melee_hit` / `_on_upslash_hit` 中检查 `is_knockback_immune()`，BOSS 返回 true，velocity 不被直接修改
- **BOSS跳跃**：JumpSmash 攻击类型，距玩家 >300px 时概率触发（阶段递增 30%→45%→60%），跳向玩家 + 落地冲击波

## BOSS 属性
- 碰撞体 radius: body 120, melee 180
- 血量: 2000, sprite scale: 5x
- 攻击: 弹幕(20dmg), 近战挥击(35dmg), 冲击波(40dmg, range 350), 跳跃重击(28dmg)
- BOSS血条: 顶部居中 600x30px, 红色fill, max_value=2000

## 战斗特效
- 挥砍特效使用 Line2D + Tween 动画（非粒子系统）
- 横斩：从下到上的弧形贝塞尔曲线（3层叠加：外发光/中层/核心高亮）
- 上劈(W+J)：竖直金色剑形光柱，blade_color=金色

## 碰撞层分配
- Layer 1: 环境(地面/墙壁)
- Layer 2: 敌人
- Layer 3: 玩家（2026-06-11从layer1分离，防止敌人被走动推挤）
- Layer 4: 子弹投射物
- Layer 8: 玩家攻击判定

## 资源清单
- 角色精灵: W.png (4方向行走动画, AtlasTexture分割)
- 敌人: 源石虫.png, 浮游炮.png
- 特效: 爆炸特效.png
- 音效: 3首BGM + 多种SFX (挥刀/枪声/爆炸/怪物等)
- 字体: IPix.ttf (像素字体)

## 用户偏好
- 注重打击张力和操作手感
- 双攻击模式切换需流畅过渡
- BOSS战需预警动画和音效提示
- 画面需流畅有质感
