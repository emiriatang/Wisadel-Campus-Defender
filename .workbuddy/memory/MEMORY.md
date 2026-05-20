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

## 碰撞层分配
- Layer 1: 玩家和环境(地面)
- Layer 2: 敌人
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
