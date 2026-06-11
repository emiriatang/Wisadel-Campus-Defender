#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""生成 stick-man 项目开发报告 Word 文档"""

from docx import Document
from docx.shared import Inches, Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
import datetime

doc = Document()

# ===== 样式设置 =====
style = doc.styles['Normal']
font = style.font
font.name = 'Arial'
font.size = Pt(11)

# ===== 封面标题 =====
doc.add_paragraph()
title = doc.add_paragraph()
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = title.add_run('stick-man\n横版卷轴2D动作游戏\n项目开发报告')
run.bold = True
run.font.size = Pt(24)
run.font.color.rgb = RGBColor(0x2B, 0x57, 0x9A)

subtitle = doc.add_paragraph()
subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = subtitle.add_run('Godot 4.6 + GDScript 2.0\nVibe Coding 开发日志')
run.font.size = Pt(14)
run.font.color.rgb = RGBColor(0x66, 0x66, 0x66)

info = doc.add_paragraph()
info.alignment = WD_ALIGN_PARAGRAPH.CENTER
info.add_run(f'日期: {datetime.date.today().strftime("%Y-%m-%d")}\n').font.size = Pt(12)
info.add_run('开发者: emiriatang').font.size = Pt(12)

doc.add_page_break()

# ==========================================
# 第一部分: 已完成功能/模块列表
# ==========================================
h1 = doc.add_heading('一、已完成功能与模块列表', level=1)

doc.add_paragraph(
    '本项目基于 Godot 4.6 引擎开发，采用信号驱动架构（EventBus）、'
    '组件化设计（HealthComponent）、敌人状态机模式。'
    '共完成 18 个 GDScript 脚本、11 个场景文件、3 个 Autoload 单例。'
)

# --- 1.1 Autoload ---
h2 = doc.add_heading('1.1 Autoload 单例系统', level=2)
table = doc.add_table(rows=4, cols=2, style='Light Shading Accent 1')
table.alignment = WD_TABLE_ALIGNMENT.CENTER
hdr = table.rows[0].cells
hdr[0].text = '文件'
hdr[1].text = '功能'
for p in hdr:
    for r in p.paragraphs:
        for run in r.runs:
            run.bold = True
table.rows[1].cells[0].text = 'scripts/autoload/event_bus.gd'
table.rows[1].cells[1].text = '全局事件总线 — 13个信号驱动跨系统通信'
table.rows[2].cells[0].text = 'scripts/autoload/game_manager.gd'
table.rows[2].cells[1].text = '游戏状态管理 — 分数、击杀数、PLAYING/PAUSED/GAME_OVER/VICTORY 四状态'
table.rows[3].cells[0].text = 'scripts/autoload/audio_manager.gd'
table.rows[3].cells[1].text = '音频管理 — 3首BGM切换 + 7种SFX播放'

# --- 1.2 玩家 ---
h2 = doc.add_heading('1.2 玩家系统', level=2)
doc.add_paragraph(
    'scripts/player/player.gd — CharacterBody2D 主控制器\n'
    'scripts/player/health_component.gd — 可复用血量组件\n'
    'scene/player.tscn — 玩家场景（AnimatedSprite2D 四方向动画）'
)
doc.add_paragraph('操作方式:', style='List Bullet')
ops = doc.add_paragraph(
    'WASD 自由移动（重力 980px/s² + 跳跃 -420px/s）\n'
    '鼠标左键：近战挥刀（伤害 15，冷却 0.35s，击退 150px/s）\n'
    '鼠标右键：远程射击（伤害 20，冷却 0.5s，子弹速度 800px/s）\n'
    'R 键：手动换弹（弹匣 6 发，换弹 1.2s）\n'
    '双模式切换带 0.25s 动画过渡'
)

# --- 1.3 武器 ---
h2 = doc.add_heading('1.3 武器系统', level=2)
table = doc.add_table(rows=3, cols=2, style='Light Shading Accent 1')
table.rows[0].cells[0].text = '文件'
table.rows[0].cells[1].text = '功能'
for p in table.rows[0].cells:
    for r in p.paragraphs:
        for run in r.runs:
            run.bold = True
table.rows[1].cells[0].text = 'scripts/weapons/bullet.gd'
table.rows[1].cells[1].text = '子弹脚本 — Area2D 直线飞行 + 碰撞检测 + 击退 + 暴击率15%'
table.rows[2].cells[0].text = 'scene/weapons/bullet.tscn'
table.rows[2].cells[1].text = '子弹场景（浮游炮.png 精灵）'

# --- 1.4 敌人 ---
h2 = doc.add_heading('1.4 敌人系统', level=2)
table = doc.add_table(rows=5, cols=2, style='Light Shading Accent 1')
table.rows[0].cells[0].text = '文件'
table.rows[0].cells[1].text = '功能'
for p in table.rows[0].cells:
    for r in p.paragraphs:
        for run in r.runs:
            run.bold = True
table.rows[1].cells[0].text = 'scripts/enemies/enemy_base.gd'
table.rows[1].cells[1].text = '敌人基类 — 6状态机(IDLE/FALLING/CHASING/ATTACKING/KNOCKED_BACK/DEAD)'
table.rows[2].cells[0].text = 'scripts/enemies/melee_enemy.gd'
table.rows[2].cells[1].text = '近战小怪 — 树上掉落→追踪→触碰攻击（源石虫.png AnimatedSprite2D）'
table.rows[3].cells[0].text = 'scripts/enemies/boss.gd'
table.rows[3].cells[1].text = 'BOSS控制器 — 3技能(弹幕/挥击/冲击) + 3阶段AI + 预警动画'
table.rows[4].cells[0].text = 'scripts/enemies/enemy_spawner.gd'
table.rows[4].cells[1].text = '敌人掉落生成器 — 挂在树木节点上，2-5秒随机1-3只'

doc.add_paragraph(
    'BOSS 技能详情:\n'
    '  1. 远程弹幕 — 扇形散射 5~11 发子弹（伤害 15）\n'
    '  2. 近战挥击 — 80px 范围判定（伤害 25，红色预警）\n'
    '  3. 范围冲击 — 200px AOE（伤害 30，黄色大范围预警）\n'
    '\n'
    'BOSS 阶段切换:\n'
    '  Phase 1 (>66% HP): 基础攻击模式\n'
    '  Phase 2 (33%-66%): 弹幕弹数 +2，冷却缩减 30%\n'
    '  Phase 3 (<33% HP): 弹幕弹数 +3，所有技能追加'
)

# --- 1.5 世界 ---
h2 = doc.add_heading('1.5 世界系统', level=2)
table = doc.add_table(rows=5, cols=2, style='Light Shading Accent 1')
table.rows[0].cells[0].text = '文件'
table.rows[0].cells[1].text = '功能'
for p in table.rows[0].cells:
    for r in p.paragraphs:
        for run in r.runs:
            run.bold = True
table.rows[1].cells[0].text = 'scripts/world/tree_spawner.gd'
table.rows[1].cells[1].text = '树木生成器 — 相机前方生成，后方自动清理，道路两侧随机分布'
table.rows[2].cells[0].text = 'scripts/world/level_manager.gd'
table.rows[2].cells[1].text = '关卡管理 — 检测玩家X>5000px → 淡入淡出切换BOSS场景'
table.rows[3].cells[0].text = 'scripts/world/boss_arena_manager.gd'
table.rows[3].cells[1].text = 'BOSS战场管理 — 连接玩家↔BOSS，监听胜负结果'
table.rows[4].cells[0].text = 'scripts/world/floor_painter.gd'
table.rows[4].cells[1].text = '地板绘制器 — 运行时用TileMapLayer.set_cell()铺设(1,0)图集瓦片'

# --- 1.6 UI ---
h2 = doc.add_heading('1.6 UI 系统', level=2)
table = doc.add_table(rows=6, cols=2, style='Light Shading Accent 1')
table.rows[0].cells[0].text = '文件'
table.rows[0].cells[1].text = '功能'
for p in table.rows[0].cells:
    for r in p.paragraphs:
        for run in r.runs:
            run.bold = True
table.rows[1].cells[0].text = 'scripts/ui/hud.gd'
table.rows[1].cells[1].text = '主HUD — 血量条 + BOSS血条 + 弹药显示器 + 分数/击杀 + 模式指示'
table.rows[2].cells[0].text = 'scripts/ui/damage_number.gd'
table.rows[2].cells[1].text = '伤害数字 — 上漂渐隐动画，暴击红色放大'
table.rows[3].cells[0].text = 'scripts/ui/damage_number_spawner.gd'
table.rows[3].cells[1].text = '伤害数字生成器 — 监听 EventBus.damage_number_request'
table.rows[4].cells[0].text = 'scripts/ui/game_over_screen.gd'
table.rows[4].cells[1].text = '游戏结束界面 — 显示最终分数/击杀数，重新开始/退出'
table.rows[5].cells[0].text = 'scripts/ui/victory_screen.gd'
table.rows[5].cells[1].text = '胜利界面 — 通关动画 + 分数结算'

# --- 1.7 场景 ---
h2 = doc.add_heading('1.7 场景结构', level=2)
doc.add_paragraph(
    '主关卡 (main_level.tscn):\n'
    '  ├── GroundVisual (TileMapLayer) + GroundCollision (StaticBody2D 10000px)\n'
    '  ├── Player (CharacterBody2D, instance)\n'
    '  ├── TreeSpawner (无限生成树木 + 敌人生成器)\n'
    '  ├── LevelManager (关卡长度控制 + 场景切换)\n'
    '  ├── HUD (CanvasLayer)\n'
    '  ├── DamageNumberSpawner + FloorPainter\n'
    '\n'
    'BOSS战场 (boss_arena.tscn):\n'
    '  ├── GroundVisual + GroundCollision (StaticBody2D 3000px)\n'
    '  ├── LeftWall (StaticBody2D 20x800px 阻挡返回)\n'
    '  ├── Player + Boss (CharacterBody2D)\n'
    '  ├── BossArenaManager (战斗初始化 + 胜败监听)\n'
    '  ├── LevelManager + HUD + DamageNumberSpawner + FloorPainter'
)

# --- 1.8 信号 ---
h2 = doc.add_heading('1.8 EventBus 信号系统（13个信号）', level=2)
signals_text = (
    'player_died()                              # 玩家死亡\n'
    'player_health_changed(current, max)        # 玩家血量变化\n'
    'player_ammo_changed(current, max)          # 弹药变化\n'
    'player_reload_state_changed(reloading)     # 换弹状态\n'
    'attack_mode_changed(mode)                  # 攻击模式切换\n'
    'enemy_killed(type, position)               # 敌人被击杀\n'
    'score_changed(new_score)                   # 分数变化\n'
    'level_completed                            # 关卡完成\n'
    'boss_spawned(boss_node)                    # BOSS生成\n'
    'boss_died()                                # BOSS死亡\n'
    'boss_health_changed(current, max)          # BOSS血量变化\n'
    'damage_number_request(amount, pos, crit)   # 伤害数字\n'
    'scene_transition_request(target)           # 场景切换'
)
doc.add_paragraph(signals_text)

# --- 1.9 碰撞层 ---
h2 = doc.add_heading('1.9 碰撞层分配', level=2)
table = doc.add_table(rows=5, cols=2, style='Light Shading Accent 1')
table.rows[0].cells[0].text = '层级'
table.rows[0].cells[1].text = '用途'
for p in table.rows[0].cells:
    for r in p.paragraphs:
        for run in r.runs:
            run.bold = True
table.rows[1].cells[0].text = 'Layer 1'
table.rows[1].cells[1].text = '玩家 + 环境（地面、墙壁、树木）'
table.rows[2].cells[0].text = 'Layer 2'
table.rows[2].cells[1].text = '敌人（小怪 + BOSS）'
table.rows[3].cells[0].text = 'Layer 4'
table.rows[3].cells[1].text = '子弹投射物'
table.rows[4].cells[0].text = 'Layer 8'
table.rows[4].cells[1].text = '玩家近战攻击判定'

# --- 1.10 数值 ---
h2 = doc.add_heading('1.10 核心数值表', level=2)
table = doc.add_table(rows=4, cols=4, style='Light Shading Accent 1')
cells = table.rows[0].cells
cells[0].text = '属性'
cells[1].text = '玩家'
cells[2].text = '小怪'
cells[3].text = 'BOSS'
for c in cells:
    for p in c.paragraphs:
        for r in p.runs:
            r.bold = True
table.rows[1].cells[0].text = '血量'
table.rows[1].cells[1].text = '100'
table.rows[1].cells[2].text = '30'
table.rows[1].cells[3].text = '500'
table.rows[2].cells[0].text = '移速'
table.rows[2].cells[1].text = '250 px/s'
table.rows[2].cells[2].text = '80 px/s'
table.rows[2].cells[3].text = '60 px/s'
table.rows[3].cells[0].text = '攻击伤害'
table.rows[3].cells[1].text = '近战15 / 远程20'
table.rows[3].cells[2].text = '10 (触碰)'
table.rows[3].cells[3].text = '弹幕15 / 挥击25 / 冲击30'

doc.add_page_break()

# ==========================================
# 第二部分: Vibe Coding 提示词日志
# ==========================================
h1 = doc.add_heading('二、Vibe Coding 提示词日志', level=1)

doc.add_paragraph(
    '以下记录了本项目使用 AI 辅助编程（Vibe Coding）的完整过程。'
    '每次对话轮次对应一个功能模块的开发、重构或修复。'
)

# Round 1
h2 = doc.add_heading('第1轮 — 项目初始化与完整架构搭建', level=2)
p = doc.add_paragraph()
p.add_run('提示词概要: ').bold = True
p.add_run(
    '用户提供了完整的游戏设计文档（GDD），包含角色操作、怪物AI、BOSS机制、场景切换、'
    '音效系统的详细规格。要求使用 Godot 引擎实现全部功能。'
)
p = doc.add_paragraph()
p.add_run('完成内容: ').bold = True
p.add_run(
    '18个 GDScript 脚本 + 11个场景文件 + 3个 Autoload 单例。'
    '建立了 EventBus 信号总线、HealthComponent 组件、敌人状态机、BOSS 三阶段 AI、'
    '场景淡入淡出切换、HUD 血量/分数/击杀显示、伤害数字飘字等完整系统。'
)

# Round 2
h2 = doc.add_heading('第2轮 — 场景UID修复', level=2)
p = doc.add_paragraph()
p.add_run('提示词: ').bold = True
p.add_run('场景解析错误 "Parse Error: Missing path field from editable tag"，场景打不开。')
p = doc.add_paragraph()
p.add_run('修复内容: ').bold = True
p.add_run(
    '移除伪造的 UID 改用 path-only 引用；纹理资源使用 .import 文件的正确 UID'
    '（源石虫 uid://dfoyf34816m4h, 浮游炮 uid://bfnejbn2j048x）；'
    '删除不兼容 Godot 4 的 [editable children="X"] 语法。'
)

# Round 3
h2 = doc.add_heading('第3轮 — 实体地面 + WASD移动 + 刷怪机制', level=2)
p = doc.add_paragraph()
p.add_run('提示词: ').bold = True
p.add_run(
    '为关卡增加实体地面，主角用 WASD 移动，普通关刷小怪，BOSS关刷BOSS。'
)
p = doc.add_paragraph()
p.add_run('完成内容: ').bold = True
p.add_run(
    '玩家从自动冲刺重构为 WASD 自由移动（重力 980 + 跳跃 -420）；'
    '地面碰撞体扩宽到 10000px（主关卡）/ 3000px（BOSS战场）；'
    '玩家自动加入 "player" 群组，相机加入 "game_camera" 群组；'
    '射击方向根据面朝方向发射；'
    '验证 TreeSpawner → EnemySpawner 刷怪链路正常。'
)

# Round 4
h2 = doc.add_heading('第4轮 — 类型错误 + AnimatedSprite2D 适配 + 地板铺设', level=2)
p = doc.add_paragraph()
p.add_run('提示词: ').bold = True
p.add_run(
    'player.gd 231行类型错误（bool不能赋给String）；'
    '敌人/BOSS节点已改为 AnimatedSprite2D；'
    '地面素材用瓦片.png的(1,0)图集坐标铺一层地板。'
)
p = doc.add_paragraph()
p.add_run('修复内容: ').bold = True
p.add_run(
    'player.gd 的 and/or 链式表达式改为三元条件；'
    'enemy_base.gd / boss.gd 的 $Sprite2D → $AnimatedSprite2D 引用修正；'
    'boss.tscn 补充 collision_mask = 1；'
    '新增 floor_painter.gd（@tool Node），用 TileMapLayer.set_cell() 运行时铺设地面瓦片，'
    '避免手动编码 PackedByteArray 的脆弱性。'
)

# Round 5
h2 = doc.add_heading('第5轮 — 枪械换弹机制', level=2)
p = doc.add_paragraph()
p.add_run('提示词: ').bold = True
p.add_run('给主角的枪加上换弹机制。')
p = doc.add_paragraph()
p.add_run('完成内容: ').bold = True
p.add_run(
    '弹匣容量 6 发，换弹时间 1.2s；'
    '每次射击消耗弹药，归零后自动触发换弹；'
    'R 键手动换弹，播放 gunload 音效；'
    '换弹期间不可射击但可自由移动 + 近战攻击；'
    'HUD 新增 AmmoLabel（显示 "Ammo: 3/6"，换弹时黄色 "RELOADING..."）；'
    'EventBus 新增 player_ammo_changed 和 player_reload_state_changed 信号。'
)

# Round 6
h2 = doc.add_heading('第6轮 — GitHub 仓库创建与推送', level=2)
p = doc.add_paragraph()
p.add_run('提示词: ').bold = True
p.add_run('把当前阶段项目上传到新建的 GitHub 库，名字和文件夹名一样。')
p = doc.add_paragraph()
p.add_run('完成内容: ').bold = True
p.add_run(
    '初始化 git 仓库，创建 Godot 专用 .gitignore；'
    '提交 79 个文件 / 2963 行代码；'
    '通过 Git Credential Manager 弹窗认证；'
    '推送到 https://github.com/emiriatang/stick_man。'
)

doc.add_page_break()

# ==========================================
# 第三部分: GitHub Repo 与 Commit History
# ==========================================
h1 = doc.add_heading('三、GitHub 仓库与提交历史', level=1)

h2 = doc.add_heading('3.1 仓库信息', level=2)
p = doc.add_paragraph()
p.add_run('仓库地址: ').bold = True
p.add_run('https://github.com/emiriatang/stick_man')
p = doc.add_paragraph()
p.add_run('仓库名称: ').bold = True
p.add_run('stick_man')
p = doc.add_paragraph()
p.add_run('拥有者: ').bold = True
p.add_run('emiriatang')
p = doc.add_paragraph()
p.add_run('可见性: ').bold = True
p.add_run('Public（请确认已在 GitHub Settings 中设置为 public）')
p = doc.add_paragraph()
p.add_run('默认分支: ').bold = True
p.add_run('master')
p = doc.add_paragraph()
p.add_run('文件数: ').bold = True
p.add_run('79 个文件')
p = doc.add_paragraph()
p.add_run('代码行数: ').bold = True
p.add_run('2,963 行（不含二进制资源文件）')

h2 = doc.add_heading('3.2 Commit 历史', level=2)
p = doc.add_paragraph()
p.add_run('当前仅有一次 Initial Commit，包含项目所有文件：\n').bold = True

p = doc.add_paragraph()
p.add_run('Commit: ').bold = True
p.add_run('771c66ed475ce8f173aec0cc677aec0a92c32b1d')
p = doc.add_paragraph()
p.add_run('Author: ').bold = True
p.add_run('emiriatang <emiriatang@users.noreply.github.com>')
p = doc.add_paragraph()
p.add_run('Date: ').bold = True
p.add_run('2026-05-20 20:55:35 +0800')
p = doc.add_paragraph()
p.add_run('Message: ').bold = True
p.add_run('Initial commit: stick-man - Godot 4.6 2D侧滚动动作游戏')

h3 = doc.add_heading('文件变更统计', level=3)
files_list = [
    '.editorconfig, .gitattributes, .gitignore',
    'project.godot (Godot 4.6 项目配置)',
    '18 个 .gd 脚本文件 + 18 个 .uid 文件',
    '11 个 .tscn 场景文件',
    '3 首 BGM (.mp3) + 10 个 SFX (.wav)',
    '7 个纹理资源 (.png) + 1 个字体 (.ttf)',
    'icon.svg (项目图标)',
    '3 个工作记忆文件 (.workbuddy/)',
]
for f in files_list:
    doc.add_paragraph(f, style='List Bullet')

doc.add_paragraph()
p = doc.add_paragraph()
p.add_run('后续开发中每次提交将在此 repo 中累积，形成完整的 commit history。').italic = True

# ===== 保存 =====
output_path = r'D:\godot项目\stick-man\.workbuddy\stick-man_开发报告.docx'
doc.save(output_path)
print(f'报告已生成: {output_path}')
