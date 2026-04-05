#!/usr/bin/env python3
"""
App图标生成脚本
自动生成所有尺寸的iOS App图标
"""

from PIL import Image, ImageDraw, ImageFont
import os

# 图标尺寸配置
ICON_SIZES = [
    (20, "Icon-20@2x.png", 2),
    (20, "Icon-20@3x.png", 3),
    (29, "Icon-29@2x.png", 2),
    (29, "Icon-29@3x.png", 3),
    (40, "Icon-40@2x.png", 2),
    (40, "Icon-40@3x.png", 3),
    (60, "Icon-60@2x.png", 2),
    (60, "Icon-60@3x.png", 3),
    (76, "Icon-76.png", 1),
    (76, "Icon-76@2x.png", 2),
    (83.5, "Icon-83.5@2x.png", 2),
    (1024, "Icon-1024.png", 1),
]

def create_icon():
    """创建图标"""
    # 创建输出目录
    output_dir = "AppIcon"
    os.makedirs(output_dir, exist_ok=True)
    
    # 创建基础图标 (1024x1024)
    base_size = 1024
    img = Image.new('RGB', (base_size, base_size), color='#007AFF')
    draw = ImageDraw.Draw(img)
    
    # 绘制圆形背景
    margin = 100
    draw.ellipse([margin, margin, base_size-margin, base_size-margin], fill='#0051D5')
    
    # 绘制锁图标 (简化版)
    lock_size = 400
    lock_x = (base_size - lock_size) // 2
    lock_y = (base_size - lock_size) // 2 + 50
    
    # 锁体
    body_height = 280
    body_top = lock_y + lock_size - body_height
    draw.rounded_rectangle(
        [lock_x, body_top, lock_x + lock_size, lock_y + lock_size],
        radius=60,
        fill='white'
    )
    
    # 锁环
    arc_width = 80
    arc_height = 250
    arc_left = lock_x + arc_width
    arc_right = lock_x + lock_size - arc_width
    arc_top = lock_y
    arc_bottom = body_top + 20
    
    # 绘制锁环（使用弧线）
    draw.arc(
        [arc_left, arc_top, arc_right, arc_bottom],
        start=180,
        end=360,
        fill='white',
        width=60
    )
    
    # 保存1024x1024图标
    img.save(os.path.join(output_dir, "Icon-1024.png"), 'PNG')
    print(f"✓ 生成: Icon-1024.png (1024x1024)")
    
    # 生成其他尺寸
    for size, filename, scale in ICON_SIZES:
        if filename == "Icon-1024.png":
            continue
        
        actual_size = int(size * scale)
        resized = img.resize((actual_size, actual_size), Image.LANCZOS)
        resized.save(os.path.join(output_dir, filename), 'PNG')
        print(f"✓ 生成: {filename} ({actual_size}x{actual_size})")
    
    print(f"\n✅ 所有图标已生成到 {output_dir} 目录")
    print(f"\n接下来请手动将这些文件添加到 Xcode 的 Assets.xcassets/AppIcon.appiconset 中")

if __name__ == "__main__":
    try:
        create_icon()
    except ImportError:
        print("❌ 缺少 Pillow 库")
        print("请运行: pip3 install Pillow")
        print("\n或者手动创建图标：")
        print("1. 在 https://www.canva.com 创建一个 1024x1024 的图标")
        print("2. 使用 https://appicon.co 生成所有尺寸")
    except Exception as e:
        print(f"❌ 生成失败: {e}")
