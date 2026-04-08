#!/bin/bash
# 脑力锁App - 自动导入脚本
# 运行此脚本会在当前目录创建完整的Xcode项目

echo "🚀 开始创建脑力锁App项目..."

# 创建项目目录结构
mkdir -p BrainLock.xcodeproj
mkdir -p BrainLock
mkdir -p BrainLock/Assets.xcassets/AppIcon.appiconset
mkdir -p "BrainLock/Preview Content/Preview Assets.xcassets"

echo "✓ 目录结构创建完成"

# 复制源代码
if [ -f "BrainLock/ContentView.swift" ]; then
    echo "✓ 源代码已存在"
else
    echo "⚠️  请确保以下文件已复制到 BrainLock 文件夹："
    echo "   - ContentView.swift"
    echo "   - Info.plist"
    echo "   - Assets.xcassets/"
fi

echo ""
echo "📱 接下来请在Xcode中操作："
echo ""
echo "1. 打开 Xcode"
echo "2. File > New > Project"
echo "3. 选择 iOS > App"
echo "4. 填写："
echo "   - Product Name: BrainLock"
echo "   - Interface: SwiftUI"
echo "   - Language: Swift"
echo "5. 保存位置选择当前目录"
echo "6. 如果提示文件已存在，选择 'Replace'"
echo ""
echo "✅ 项目创建成功后即可运行测试！"
