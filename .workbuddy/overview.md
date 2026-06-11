# 三项优化完成 — 2026-06-11

## 1. 设置面板卡死修复 ✅

### 根因
`SettingsPanel._input` 和 `GlobalUI._unhandled_input` **同时监听 `ui_cancel`(ESC)**，形成 toggle 死循环：
- 按 ESC → SettingsPanel 先捕获 → `close_settings()` → `_settings_open=false`
- 同一帧 → GlobalUI 收到 → 看到面板已关 → 重新 `open_settings()` → 无限往复
- 在游戏场景中还会触发 `GameManager` 的 pause/resume 反复切换

### 修复内容
| 文件 | 修改 |
|------|------|
| `scripts/ui/settings_panel.gd` | 移除 `_input()` 中的ESC处理 |
| `scripts/autoload/global_ui.gd` | 添加 `_esc_blocked` guard + `await process_frame` 防抖 |
| `scripts/autoload/settings_manager.gd` | `_apply_all` 中视频设置改为 `call_deferred` 延迟执行 |
| 同上 | `set_quality()` 添加 RID 有效性检查，防止 autoload init 时 viewport 未就绪崩溃 |
| 同上 | 亮度遮罩 `z_index = -100`，确保不遮挡UI |

---

## 2. 刀剑挥砍特效（从下到上的光）✅

从 GPUParticles2D 改为 **Line2D + Tween 动画**，三层叠加：

### 横斩（J键普通挥刀）
- 从左下到右上的**二次贝塞尔弧线**
- **外发光层**（宽18px，alpha 0.3）
- **中层光晕**（宽12px，alpha 0.6）  
- **核心高亮**（宽6px，白色）
- 宽度曲线模拟能量消散感（中间粗、两端细）

### 上劈（W+J）
- 竖直向上的剑形光柱，顶部微展
- 金色 blade_color `Color(0.9, 0.75, 0.1)`
- 动画：0.04s闪现 → 短暂保持 → 衰减消失

| 文件 | 修改 |
|------|------|
| `scripts/effects/lightsaber_effect.gd` | 完全重写（Line2D三类叠加 + Tween动画） |
| `scripts/player/player.gd` | 两个spawn方法传入 `slash_direction` 和颜色参数 |
| `scene/effects/lightsaber_effect.tscn` | 更新匹配新属性 |

---

## 3. 游戏结束直接致谢页 ✅

### 流程变化
```
旧流程: 玩家死亡 → GameOver画面 → 手动选择  
        BOSS死亡 → Victory画面(3秒) → 致谢

新流程: 玩家死亡 → 致谢页
        BOSS死亡 → 致谢页
```

### 致谢页变化
- **"感谢游玩！"** + 最终得分/击杀数 置于致谢内容上方
- 所有内容在 `ScrollContainer` 中**居中排列**
- 顶部 spacer → 感谢语 → 分隔线 → "— 致 谢 —" → 名单 → 底部 spacer
- 感谢游玩随致谢一起滚动
- 滚动完成后自动回主菜单

| 文件 | 修改 |
|------|------|
| `scripts/ui/hud.gd` | `_on_player_died` 和 `_on_level_completed` 都改为跳 credits |
| `scripts/ui/credits_screen.gd` | 添加"感谢游玩！"+ 分数击杀显示，居中布局，结束时 reset |
| `scene/ui/credits_screen.tscn` | 重构节点结构（感谢语放入ScrollContainer） |

---

## 4. BOSS体积/碰撞/跳跃/击退免疫/血条增强 ✅

### 体积放大
| 项目 | 旧值 | 新值 |
|------|------|------|
| 碰撞体 body radius | 48 | 120 |
| 碰撞体 melee radius | 80 | 180 |
| 精灵 scale | 1 | 5 |
| WarningArea scale | 2 | 4 |
| 血量 | 500 | 2000 |
| move_speed | 60 | 100 |
| gravity | 980 | 1200 |

### 跳跃能力
- 新增 `JUMP_SMASH` 攻击类型
- 距玩家 >300px 时30%→45%→60%概率触发（随阶段递增）
- 蓄力预警(0.4s) → 向玩家跳起(`jump_velocity=-550`) → 落地冲击波(28dmg)
- 专用 `_wait_until_landed()` 等待落地（最多3s guard）

### 击退免疫修复
**旧问题**：Player 直接 `body.velocity += knockback` 绕过 BOSS 的 `apply_knockback()` override  
**修复**：
- BOSS 新增 `is_knockback_immune()` 返回 `true`
- Player `_on_melee_hit` / `_on_upslash_hit` 在修改 velocity 前检查 immunity

### BOSS血条
- 顶部居中 600×30px，红色fill + 暗红border背景
- 金色 "◆ BOSS ◆" 标签 (font_size=18)
- max_value 设为 2000（动态由脚本覆盖）
- 白色数值标签 14px

| 文件 | 修改 |
|------|------|
| `scene/enemies/boss.tscn` | 增大碰撞半径/精灵缩放/血量 |
| `scripts/enemies/boss.gd` | 新增跳跃系统/JumpSmash/参数上调/`is_knockback_immune` |
| `scripts/player/player.gd` | 击退前检查 `is_knockback_immune()` |
| `scene/ui/hud.tscn` | Boss血条 600×30px + boss专用 stylebox |
| `scripts/ui/hud.gd` | 无结构性改动（动态 max_value 已正确） |

---

## 5. 敌人碰撞推挤修复 + 攻击hitbox扩大 ✅

### 根因
玩家 `collision_layer=1` 和地面混在同一层 → 敌人 `collision_mask=1` 既检测地面又检测玩家 → 敌人 `move_and_slide()` 检测到玩家重叠就推走自己

### 碰撞层重构
| | 旧 layer | 新 layer | 说明 |
|------|---------|---------|------|
| 玩家(body) | 1 | **3** (bit=4) | 与地面分离 |
| 敌人(body) mask | 默认1 | 显式1 | 只检测地面(层1) |
| BOSS MeleeHitBox mask | 1 | **4** | 检测新层3玩家 |
| 子弹 Area2D mask | 2 | **6** (2+4) | 同时检测敌人+玩家 |

### 攻击hitbox扩大（匹配视觉弧线）
| 碰撞盒 | 旧 | 新 |
|------|------|------|
| MeleeHitBox 矩形 | 50×40 | **80×65** |
| MeleeHitBox 位置 | (35, 0) | **(40, -10)** |
| UpSlashHitBox 矩形 | 40×50 | **55×80** |
| UpSlashHitBox 位置 | (0, -45) | **(0, -50)** |

| 文件 | 修改 |
|------|------|
| `scene/player.tscn` | layer 1→4, hitbox尺寸/位置扩大 |
| `scripts/player/player.gd` | `_enable_melee_hitbox` 位置更新, melee_range→80 |
| `scene/enemies/melee_enemy.tscn` | 显式 `collision_mask = 1` |
| `scene/enemies/boss.tscn` | MeleeHitBox mask 1→4 |
| `scene/weapons/bullet.tscn` | layer 4→8, mask 2→6 |
