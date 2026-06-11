#!/usr/bin/env python3
"""生成 stick-man 游戏项目演示 PPT"""

from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
import os

# ── 颜色常量 ──
BG_DARK = RGBColor(0x1A, 0x1A, 0x2E)      # 深蓝黑背景
BG_MEDIUM = RGBColor(0x16, 0x21, 0x3E)     # 中蓝背景
ACCENT_BLUE = RGBColor(0x00, 0xD2, 0xFF)   # 亮蓝色强调
ACCENT_GREEN = RGBColor(0x00, 0xE6, 0x76)  # 绿色强调
ACCENT_ORANGE = RGBColor(0xFF, 0x8C, 0x00) # 橙色强调
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
LIGHT_GRAY = RGBColor(0xCC, 0xCC, 0xCC)
DARK_GRAY = RGBColor(0x33, 0x33, 0x44)
RED = RGBColor(0xFF, 0x45, 0x45)

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)

SLIDE_W = Inches(13.333)
SLIDE_H = Inches(7.5)


def set_bg(slide, color):
    """设置幻灯片背景色"""
    bg = slide.background
    fill = bg.fill
    fill.solid()
    fill.fore_color.rgb = color


def add_shape_bg(slide, x, y, w, h, color, alpha=None):
    """添加矩形背景块"""
    shape = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, x, y, w, h)
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    if alpha is not None:
        shape.fill.fore_color.brightness = alpha
    return shape


def add_text(slide, x, y, w, h, text, font_size=24, color=WHITE, bold=False, align=PP_ALIGN.LEFT, font_name="Microsoft YaHei"):
    """添加文本框"""
    txBox = slide.shapes.add_textbox(x, y, w, h)
    tf = txBox.text_frame
    tf.word_wrap = True
    p = tf.paragraphs[0]
    p.text = text
    p.font.size = Pt(font_size)
    p.font.color.rgb = color
    p.font.bold = bold
    p.font.name = font_name
    p.alignment = align
    return txBox


def add_bullet_list(slide, x, y, w, h, items, font_size=20, color=WHITE, bullet_color=ACCENT_BLUE):
    """添加带项目符号的列表"""
    txBox = slide.shapes.add_textbox(x, y, w, h)
    tf = txBox.text_frame
    tf.word_wrap = True
    for i, item in enumerate(items):
        if i == 0:
            p = tf.paragraphs[0]
        else:
            p = tf.add_paragraph()
        p.text = f"▸ {item}"
        p.font.size = Pt(font_size)
        p.font.color.rgb = color
        p.font.name = "Microsoft YaHei"
        p.space_after = Pt(8)
    return txBox


def add_accent_line(slide, x, y, w, color=ACCENT_BLUE):
    """添加装饰线条"""
    shape = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, x, y, w, Pt(4))
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape


def add_card(slide, x, y, w, h, title, items, title_color=ACCENT_BLUE, bg_color=BG_MEDIUM):
    """添加信息卡片"""
    add_shape_bg(slide, x, y, w, h, bg_color)
    add_accent_line(slide, x, y, w, title_color)
    add_text(slide, x + Inches(0.3), y + Inches(0.2), w - Inches(0.6), Inches(0.5),
             title, font_size=22, color=title_color, bold=True)
    add_bullet_list(slide, x + Inches(0.3), y + Inches(0.7), w - Inches(0.6), h - Inches(0.9),
                    items, font_size=16, color=LIGHT_GRAY)


# ============================================================
# 第1页：标题页
# ============================================================
slide1 = prs.slides.add_slide(prs.slide_layouts[6])  # 空白布局
set_bg(slide1, BG_DARK)

# 装饰矩形
add_shape_bg(slide1, Inches(0), Inches(0), SLIDE_W, Inches(0.15), ACCENT_BLUE)
add_shape_bg(slide1, Inches(0), SLIDE_H - Inches(0.15), SLIDE_W, Inches(0.15), ACCENT_BLUE)

# 标题
add_text(slide1, Inches(1), Inches(1.8), Inches(11), Inches(1.2),
         "火柴人动作游戏", font_size=54, color=WHITE, bold=True, align=PP_ALIGN.CENTER)
add_text(slide1, Inches(1), Inches(3.0), Inches(11), Inches(0.8),
         "Stick Man Action Game", font_size=32, color=ACCENT_BLUE, bold=False, align=PP_ALIGN.CENTER)

add_accent_line(slide1, Inches(5), Inches(4.0), Inches(3.333), ACCENT_BLUE)

add_text(slide1, Inches(1), Inches(4.5), Inches(11), Inches(0.6),
         "基于 Godot 4.6 引擎开发的 2D 横版动作游戏", font_size=22, color=LIGHT_GRAY, align=PP_ALIGN.CENTER)

add_text(slide1, Inches(1), Inches(5.8), Inches(11), Inches(0.5),
         "演示时长：5 分钟", font_size=18, color=LIGHT_GRAY, align=PP_ALIGN.CENTER)


# ============================================================
# 第2页：项目介绍 - 为什么做
# ============================================================
slide2 = prs.slides.add_slide(prs.slide_layouts[6])
set_bg(slide2, BG_DARK)

add_text(slide2, Inches(0.8), Inches(0.4), Inches(6), Inches(0.7),
         "项目背景", font_size=36, color=ACCENT_BLUE, bold=True)
add_accent_line(slide2, Inches(0.8), Inches(1.1), Inches(2), ACCENT_BLUE)

add_text(slide2, Inches(0.8), Inches(1.4), Inches(5.5), Inches(1.5),
         "为什么要做这个项目？", font_size=28, color=WHITE, bold=True)

items = [
    "游戏开发学习：掌握 Godot 引擎的核心工作流",
    "动作游戏原型：验证 2D 横版战斗系统的可行性",
    "AI 辅助开发：全程使用 AI 工具辅助编码和美术",
    "完整游戏流程：从主菜单到通关的完整体验",
]
add_bullet_list(slide2, Inches(0.8), Inches(2.5), Inches(5.5), Inches(3.5),
                items, font_size=20, color=LIGHT_GRAY)

# 右侧卡片
add_card(slide2, Inches(7), Inches(1.4), Inches(5.5), Inches(2.5),
         "技术栈", [
             "引擎：Godot 4.6 (GDScript)",
             "渲染：Forward Plus + D3D12",
             "物理：Jolt Physics",
             "音频：Godot AudioServer",
             "UI：Control 节点 + CanvasLayer",
         ], ACCENT_GREEN)

add_card(slide2, Inches(7), Inches(4.2), Inches(5.5), Inches(2.5),
         "开发工具", [
             "代码编辑：AI 辅助编程",
             "美术资源：AI 生成像素画",
             "音频资源：免费音效素材",
             "版本控制：Git",
         ], ACCENT_ORANGE)


# ============================================================
# 第3页：项目介绍 - 方法与架构
# ============================================================
slide3 = prs.slides.add_slide(prs.slide_layouts[6])
set_bg(slide3, BG_DARK)

add_text(slide3, Inches(0.8), Inches(0.4), Inches(6), Inches(0.7),
         "系统架构", font_size=36, color=ACCENT_BLUE, bold=True)
add_accent_line(slide3, Inches(0.8), Inches(1.1), Inches(2), ACCENT_BLUE)

# 左侧：核心模块
add_card(slide3, Inches(0.8), Inches(1.5), Inches(3.7), Inches(5.5),
         "核心模块", [
             "玩家系统：移动/跳跃/攻击/换弹",
             "战斗系统：近战/远程/伤害计算",
             "敌人系统：AI 追踪/攻击/死亡",
             "波次生成：两种模式随机生成",
             "Boss 系统：三阶段 AI + 三种技能",
             "UI 系统：主菜单/设置/致谢/HUD",
             "持久化：ConfigFile 保存设置",
         ], ACCENT_BLUE)

# 中间：Autoload 单例
add_card(slide3, Inches(4.8), Inches(1.5), Inches(3.7), Inches(5.5),
         "Autoload 单例", [
             "EventBus：全局信号总线",
             "GameManager：游戏状态/分数",
             "AudioManager：音频管理",
             "SettingsManager：设置持久化",
             "GlobalUI：全局 ESC 处理",
             "———",
             "解耦模块，降低依赖",
         ], ACCENT_GREEN)

# 右侧：场景结构
add_card(slide3, Inches(8.8), Inches(1.5), Inches(3.7), Inches(5.5),
         "场景结构", [
             "MainMenu → 主菜单",
             "MainLevel → 普通关卡",
             "BossArena → Boss 战",
             "Victory → 胜利画面",
             "Credits → 致谢画面",
             "GameOver → 失败画面",
             "———",
             "线性流程，完整体验",
         ], ACCENT_ORANGE)


# ============================================================
# 第4页：项目介绍 - 解决的问题
# ============================================================
slide4 = prs.slides.add_slide(prs.slide_layouts[6])
set_bg(slide4, BG_DARK)

add_text(slide4, Inches(0.8), Inches(0.4), Inches(6), Inches(0.7),
         "解决的核心问题", font_size=36, color=ACCENT_BLUE, bold=True)
add_accent_line(slide4, Inches(0.8), Inches(1.1), Inches(2), ACCENT_BLUE)

# 三列卡片
problems = [
    ("游戏循环", ACCENT_BLUE, [
        "完整的主菜单 → 战斗 → 胜利流程",
        "ESC 全局设置面板覆盖层",
        "关卡过渡与场景管理",
        "设置实时生效 + 持久化存储",
    ]),
    ("战斗系统", ACCENT_GREEN, [
        "近战/远程双模式攻击",
        "弹匣 + 备弹弹药系统",
        "敌人死亡掉落拾取物",
        "伤害数字浮动显示",
    ]),
    ("敌人 AI", ACCENT_ORANGE, [
        "两种生成模式（横推/掉落）",
        "追踪/攻击/受击状态机",
        "Boss 三阶段 + 三种技能",
        "波次生成器控制节奏",
    ]),
]

for i, (title, color, items) in enumerate(problems):
    x = Inches(0.8 + i * 4.1)
    add_card(slide4, x, Inches(1.5), Inches(3.7), Inches(5.0),
             title, items, color)


# ============================================================
# 第5页：演示视频占位
# ============================================================
slide5 = prs.slides.add_slide(prs.slide_layouts[6])
set_bg(slide5, BG_DARK)

add_text(slide5, Inches(0.8), Inches(0.4), Inches(6), Inches(0.7),
         "运行演示", font_size=36, color=ACCENT_BLUE, bold=True)
add_accent_line(slide5, Inches(0.8), Inches(1.1), Inches(2), ACCENT_BLUE)

# 视频占位框
video_box = add_shape_bg(slide5, Inches(1.5), Inches(1.8), Inches(10), Inches(5.2),
                         DARK_GRAY)

add_text(slide5, Inches(2), Inches(3.5), Inches(9), Inches(1),
         "[ 在此插入演示视频 ]", font_size=36, color=LIGHT_GRAY, align=PP_ALIGN.CENTER)
add_text(slide5, Inches(2), Inches(4.5), Inches(9), Inches(0.6),
         "建议录制：主菜单 → 设置 → 开始游戏 → 战斗 → Boss 战 → 胜利 → 致谢",
         font_size=18, color=LIGHT_GRAY, align=PP_ALIGN.CENTER)

add_text(slide5, Inches(0.8), Inches(6.6), Inches(11), Inches(0.5),
         "提示：在 PowerPoint 中右键点击灰色区域 → 插入视频 → 选择录制的 .mp4 文件",
         font_size=14, color=ACCENT_ORANGE, align=PP_ALIGN.LEFT)


# ============================================================
# 第6页：功能讲解 - 启动流程
# ============================================================
slide6 = prs.slides.add_slide(prs.slide_layouts[6])
set_bg(slide6, BG_DARK)

add_text(slide6, Inches(0.8), Inches(0.4), Inches(6), Inches(0.7),
         "功能讲解：启动流程", font_size=36, color=ACCENT_BLUE, bold=True)
add_accent_line(slide6, Inches(0.8), Inches(1.1), Inches(2), ACCENT_BLUE)

# 流程图
flow_items = [
    ("1. 启动游戏", "加载 main_menu.tscn 场景"),
    ("2. 主菜单", "三个居中按钮：开始/设置/退出"),
    ("3. 点击开始", "过渡到 main_level.tscn"),
    ("4. 关卡完成", "自动过渡到 boss_arena.tscn"),
    ("5. Boss 击败", "显示胜利画面"),
    ("6. 3秒后", "自动跳转致谢画面"),
]

for i, (title, desc) in enumerate(flow_items):
    y = Inches(1.5 + i * 0.9)
    add_shape_bg(slide6, Inches(1), y, Inches(5), Inches(0.75), BG_MEDIUM)
    add_text(slide6, Inches(1.2), y + Inches(0.05), Inches(4.5), Inches(0.35),
             title, font_size=18, color=ACCENT_GREEN, bold=True)
    add_text(slide6, Inches(1.2), y + Inches(0.38), Inches(4.5), Inches(0.35),
             desc, font_size=14, color=LIGHT_GRAY)

# 右侧：ESC 系统
add_card(slide6, Inches(6.5), Inches(1.5), Inches(6), Inches(5.2),
         "ESC 全局设置系统", [
             "任意界面按 ESC 打开设置面板",
             "设置面板叠加在当前画面上方",
             "30% 透明度黑色覆盖层",
             "包含：音频设置（主音量/BGM/SFX）",
             "包含：画面设置（亮度/分辨率/全屏）",
             "所有参数实时生效",
             "ConfigFile 持久化存储",
             "再次 ESC 或点击关闭返回原界面",
             "———",
             "GlobalUI autoload 统一管理",
             "SettingsManager autoload 持久化",
         ], ACCENT_GREEN)


# ============================================================
# 第7页：功能讲解 - 玩家操作
# ============================================================
slide7 = prs.slides.add_slide(prs.slide_layouts[6])
set_bg(slide7, BG_DARK)

add_text(slide7, Inches(0.8), Inches(0.4), Inches(6), Inches(0.7),
         "功能讲解：玩家操作", font_size=36, color=ACCENT_BLUE, bold=True)
add_accent_line(slide7, Inches(0.8), Inches(1.1), Inches(2), ACCENT_BLUE)

# 操作列表
add_card(slide7, Inches(0.8), Inches(1.5), Inches(3.7), Inches(5.2),
         "移动控制", [
             "A / ← ：向左移动",
             "D / → ：向右移动",
             "W / K ：跳跃（可二段跳）",
             "物理引擎驱动，有惯性",
         ], ACCENT_BLUE)

add_card(slide7, Inches(4.8), Inches(1.5), Inches(3.7), Inches(5.2),
         "战斗操作", [
             "J ：近战攻击（三连击）",
             "I ：远程射击（消耗弹药）",
             "R ：换弹（从备弹补充）",
             "攻击时无法移动（硬直）",
         ], ACCENT_GREEN)

add_card(slide7, Inches(8.8), Inches(1.5), Inches(3.7), Inches(5.2),
         "弹药系统", [
             "弹匣容量：6 发",
             "初始备弹：18 发",
             "换弹时间：1.2 秒",
             "击杀敌人掉落 3 发备弹",
             "拾取物带发光闪烁效果",
         ], ACCENT_ORANGE)


# ============================================================
# 第8页：功能讲解 - 敌人系统
# ============================================================
slide8 = prs.slides.add_slide(prs.slide_layouts[6])
set_bg(slide8, BG_DARK)

add_text(slide8, Inches(0.8), Inches(0.4), Inches(6), Inches(0.7),
         "功能讲解：敌人系统", font_size=36, color=ACCENT_BLUE, bold=True)
add_accent_line(slide8, Inches(0.8), Inches(1.1), Inches(2), ACCENT_BLUE)

# 敌人类型
add_card(slide8, Inches(0.8), Inches(1.5), Inches(3.7), Inches(5.2),
         "近战小怪 (MeleeEnemy)", [
             "继承 EnemyBase 基类",
             "两种生成模式：",
             "  RIGHT_FLANK：右侧横推",
             "  TOP_DROP：顶部掉落",
             "AI 状态：追踪/攻击/受击",
             "死亡掉落备弹拾取物",
             "血量：100 | 伤害：10",
         ], ACCENT_BLUE)

add_card(slide8, Inches(4.8), Inches(1.5), Inches(3.7), Inches(5.2),
         "Boss (Boss)", [
             "三阶段 AI（按血量切换）",
             "阶段1：远程弹幕攻击",
             "阶段2：近战挥击 + 冲击波",
             "阶段3：狂暴模式",
             "血量：500 | 多种技能组合",
             "死亡触发胜利画面",
         ], ACCENT_GREEN)

add_card(slide8, Inches(8.8), Inches(1.5), Inches(3.7), Inches(5.2),
         "波次生成器 (TreeSpawner)", [
             "两种生成模式：",
             "  右侧横推：间隔 3-6 秒",
             "  顶部掉落：间隔 4-8 秒",
             "支持绑定顶部生成节点",
             "通过 game_camera 组定位",
             "根据玩家位置动态生成",
         ], ACCENT_ORANGE)


# ============================================================
# 第9页：功能讲解 - UI 系统
# ============================================================
slide9 = prs.slides.add_slide(prs.slide_layouts[6])
set_bg(slide9, BG_DARK)

add_text(slide9, Inches(0.8), Inches(0.4), Inches(6), Inches(0.7),
         "功能讲解：UI 系统", font_size=36, color=ACCENT_BLUE, bold=True)
add_accent_line(slide9, Inches(0.8), Inches(1.1), Inches(2), ACCENT_BLUE)

# UI 组件
ui_cards = [
    ("主菜单 (MainMenu)", ACCENT_BLUE, [
        "CenterContainer 完美居中",
        "标题 + 三个按钮",
        "开始游戏 / 设置 / 退出",
    ]),
    ("HUD", ACCENT_GREEN, [
        "左上：血量条",
        "右上：弹匣/备弹显示",
        "中上：Boss 血条（Boss 战时）",
        "浮动伤害数字",
    ]),
    ("胜利画面 (Victory)", ACCENT_ORANGE, [
        "显示最终分数",
        "三个按钮：重来/致谢/退出",
        "3秒后自动跳转致谢",
    ]),
    ("致谢画面 (Credits)", RED, [
        "中英日三语致谢名单",
        "随机排序 + 自动滚动",
        "右上角 ESC 跳过提示",
        "ESC 返回主菜单",
    ]),
]

for i, (title, color, items) in enumerate(ui_cards):
    x = Inches(0.8 + i * 3.1)
    add_card(slide9, x, Inches(1.5), Inches(2.8), Inches(4.5),
             title, items, color)


# ============================================================
# 第10页：总结
# ============================================================
slide10 = prs.slides.add_slide(prs.slide_layouts[6])
set_bg(slide10, BG_DARK)

add_shape_bg(slide10, Inches(0), Inches(0), SLIDE_W, Inches(0.15), ACCENT_BLUE)
add_shape_bg(slide10, Inches(0), SLIDE_H - Inches(0.15), SLIDE_W, Inches(0.15), ACCENT_BLUE)

add_text(slide10, Inches(1), Inches(1.5), Inches(11), Inches(1),
         "项目总结", font_size=42, color=WHITE, bold=True, align=PP_ALIGN.CENTER)

add_accent_line(slide10, Inches(5), Inches(2.6), Inches(3.333), ACCENT_BLUE)

summary_items = [
    "完整的游戏流程：主菜单 → 战斗 → Boss → 胜利 → 致谢",
    "双模式战斗系统：近战三连击 + 远程弹药系统",
    "智能敌人 AI：波次生成 + Boss 三阶段",
    "全局设置系统：ESC 覆盖层 + 实时生效 + 持久化",
    "AI 辅助开发：代码 + 美术 + 设计全程 AI 参与",
]
add_bullet_list(slide10, Inches(2), Inches(3.2), Inches(9), Inches(3),
                summary_items, font_size=22, color=LIGHT_GRAY)

add_text(slide10, Inches(1), Inches(6.2), Inches(11), Inches(0.6),
         "感谢观看！", font_size=28, color=ACCENT_BLUE, bold=True, align=PP_ALIGN.CENTER)


# ── 保存 ──
output_path = os.path.join(r"D:\godot项目\stick-man", "stick_man_presentation.pptx")
prs.save(output_path)
print(f"PPT 已保存: {output_path}")
