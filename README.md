# 校园守卫战 — Campus Defender

> Godot 4.6 2D 横版平台闯关游戏 | 以上海师范大学校园为背景

## 简介

一款以上海师范大学校园实景为背景的 2D 横版平台闯关游戏。玩家操控角色使用近战光剑与远程浮游炮双攻击模式，在校园场景中击退敌人，最终进入 BOSS 战场击败首领，守护校园安宁。

游戏场景采用真实校园照片经 AI 转换为像素风格，还原上师大校园风貌。

## 操作说明

| 按键 | 功能 |
|------|------|
| A / D | 左右移动 |
| W | 跳跃 |
| S | 空中快速下落 |
| J | 近战攻击 |
| W + J | 上劈攻击（高伤害 + 击飞） |
| I | 远程射击 |
| R | 换弹（远程模式） |
| ESC | 暂停 / 设置 |

## 游戏流程

1. **开场**：角色从天而降 → 着陆缓冲 → "看来，就是这里了"
2. **主关卡**：校园马路场景，敌人生成器周期性刷怪，到达终点触发场景切换
3. **BOSS 战**：3 阶段 AI（散弹/波状/螺旋弹幕 + 跳跃重击），击败即胜利
4. **死亡**：叙事对话 → 自动重开，BOSS 血量降低 20%
5. **通关**：角色立绘 + 对话 → 致谢页自动滚动

## 功能特性

- 双攻击模式：近战光剑（J / W+J 上劈）+ 远程浮游炮（I 键，弹匣 6 发，R 键换弹）
- 切换时浮游炮自动显示/隐藏，HUD 模式指示器颜色变化
- 3 阶段 BOSS AI（每种阶段弹幕模式不同，附带跳跃重击和预警动画）
- 双模式敌人生成（右翼冲锋 + 高空坠落）
- AI 像素化校园场景背景
- 完整 UI（主菜单 / HUD / 设置面板 / 致谢页）
- 开场与结尾叙事动画
- 设置保存（音量/BGM/SFX/亮度/分辨率/画质）

## 环境要求

- Godot Engine 4.6 或更高版本
- Windows 10+ / macOS / Linux
- 分辨率支持：960×540 至 2560×1440

## 启动步骤

```bash
git clone https://github.com/emiriatang/Wisadel-Campus-Defender.git
```

打开 Godot 4.6 → Import → 选择 `project.godot` → 等待资源导入 → ▶ 运行（F5）

## 项目结构

```
├── resources/           # 素材（图片、音效、字体）
│   ├── texture/         # 游戏贴图、精灵、背景
│   ├── audio/           # BGM 和 SFX
│   └── font/            # 像素字体
├── scene/               # 场景文件
│   ├── levels/          # 主关卡、BOSS 战场
│   ├── enemies/         # 小怪、BOSS
│   ├── ui/              # 主菜单、HUD、设置、致谢等
│   ├── weapons/         # 子弹
│   ├── effects/         # 光剑特效
│   ├── items/           # 弹药拾取
│   └── world/           # 树木等场景物件
├── scripts/             # GDScript 源码
│   ├── autoload/        # 全局单例（EventBus、GameManager 等）
│   ├── player/          # 玩家控制器、血量组件
│   ├── enemies/         # 敌人 AI 状态机、BOSS 控制器、生成器
│   ├── weapons/         # 子弹逻辑
│   ├── ui/              # 各 UI 界面逻辑
│   ├── effects/         # 特效逻辑
│   ├── items/           # 拾取物逻辑
│   └── world/           # 关卡管理、相机、地图工具
├── project.godot        # 工程文件
└── README.md
```

## 技术栈

- **引擎**：Godot 4.6（Forward+ 渲染，Jolt Physics）
- **语言**：GDScript 2.0
- **架构**：信号驱动（EventBus），组件化（HealthComponent），状态机（Enemy AI）
- **特效**：Line2D + Tween（光剑三层叠加贝塞尔弧线）
- **场景美术**：真实照片 → AI 像素化 → 游戏背景

## License

MIT
