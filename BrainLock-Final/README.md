# 🧠 脑力锁 BrainLock - Xcode项目包

## ⚠️ 重要说明

**这个文件夹只包含Swift源代码和图标资源**
**不要复制Info.plist或其他配置文件，Xcode会自动生成**

---

## ✅ 正确导入步骤（3分钟）

### 第1步：创建Xcode项目

```
1. 打开 Xcode
2. File > New > Project
3. 选择 iOS > App
4. 填写：
   - Product Name: BrainLock
   - Interface: SwiftUI
   - Language: Swift
5. 点击 Next → Create
```

### 第2步：替换代码文件

```
1. 在Xcode左侧，展开 BrainLock 项目
2. 删除 ContentView.swift（右鍵 > Delete > Remove Reference）
3. 把本文件夹的 ContentView.swift 拖入
4. 勾选 ✅ Copy items if needed → Finish
```

### 第3步：替换图标资源

```
1. 删除Xcode中的 Assets.xcassets 里的 AppIcon
2. 把本文件夹的 Assets.xcassets 整个拖入
3. 勾选 ✅ Copy items if needed → Finish
```

### 第4步：运行测试

```
按 ⌘ + R
```

---

## 📱 App功能

- 🏠 **首页**：今日专注时长、完成任务数、待整理想法数统计
- ✅ **任务**：创建、完成、删除任务
- ⏱️ **专注**：25分钟番茄钟计时器
- 💡 **想法**：记录灵感，一键转为任务

---

## 📁 文件结构

```
BrainLock/
├── ContentView.swift    ← 复制这个
└── Assets.xcassets/    ← 复制这个
    ├── AppIcon.appiconset/    ← 12个尺寸图标
    └── AccentColor.colorset/  ← 强调色
```

---

## ⚠️ 不要复制这些

```
❌ Info.plist（Xcode自动生成）
❌ BrainLockApp.swift（Xcode自动生成）
❌ 其他plist文件
```

---

## 🔧 如果运行失败

1. **Clean Build**: Product > Clean Build Folder (⌘+Shift+K)
2. **重启Xcode**: 完全退出后重新打开
3. **检查签名**: Project > Signing & Capabilities > 选择Team

---

**版本**: v1.0 MVP
**更新时间**: 2026-04-05 21:28
