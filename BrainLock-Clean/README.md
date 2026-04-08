# 🚀 脑力锁App - 正确导入方法

## ⚠️ 重要：这个版本只包含Swift代码和图标

**不要复制旧的Info.plist！Xcode会自动生成！**

---

## ✅ 正确步骤（3分钟）

### 第1步：创建干净的Xcode项目

```
1. 打开 Xcode
2. File > New > Project
3. 选择 iOS > App
4. 填写：
   - Product Name: BrainLock
   - Interface: SwiftUI
   - Language: Swift
5. 点击 Next
6. 选择保存位置（桌面或文档）
7. 点击 Create
8. ✅ 项目创建成功！会看到默认的 "Hello World"
```

### 第2步：替换代码文件

```
1. 在Xcode左侧，找到 "BrainLock" 文件夹
2. 展开它，找到 ContentView.swift
3. 右键点击 ContentView.swift
4. 选择 "Delete" > "Remove Reference"（不要Move to Trash）
5. ✅ 现在 ContentView.swift 已删除

6. 打开Finder，找到解压的文件夹
7. 把 BrainLock/ContentView.swift 拖进Xcode的BrainLock文件夹
8. 勾选 ✅ "Copy items if needed"
9. 点击 Finish
10. ✅ 代码已替换！
```

### 第3步：替换图标资源

```
1. 在Finder中打开 BrainLock/Assets.xcassets
2. 确保里面有 AppIcon.appiconset 和 AccentColor.colorset

3. 在Xcode中，点击 Assets.xcassets
4. 删除里面的 AppIcon（右键 > Delete > Remove Reference）

5. 把Finder中的 Assets.xcassets 整个拖进Xcode的BrainLock文件夹
6. 勾选 ✅ "Copy items if needed"
7. 点击 Finish
8. ✅ 图标已替换！
```

### 第4步：运行测试

```
按 ⌘ + R
等待编译完成
✅ App运行成功！
```

---

## ❌ 不要这样做

```
1. ❌ 不要把我们文件夹里的任何 plist 文件拖进Xcode
2. ❌ 不要复制整个 BrainLock 文件夹到Xcode项目
3. ❌ 不要让Xcode创建项目时选择我们的文件夹作为保存位置
```

---

## 📁 正确文件结构

```
解压后：
BrainLock/
├── ContentView.swift      ✅ 复制这个
└── Assets.xcassets/      ✅ 复制这个
    ├── AppIcon.appiconset/
    └── AccentColor.colorset/

不要复制：
❌ Info.plist
❌ BrainLockApp.swift（Xcode会自动生成）
```

---

## 🔧 如果遇到问题

### 错误1：编译错误
```
解决：Product > Clean Build Folder (⌘+Shift+K)
然后重新按 ⌘+R
```

### 错误2：找不到文件
```
解决：确保只拖了 ContentView.swift 和 Assets.xcassets
不要拖其他文件
```

### 错误3：图标不显示
```
解决：确保 Assets.xcassets 里的 AppIcon.appiconset 包含所有图标文件
```

---

## 📱 App功能预览

- 首页：统计卡片 + 快速操作
- 任务：创建/完成/删除任务
- 专注：25分钟番茄钟计时器
- 想法：记录灵感并转换为任务

---

**按照以上步骤，3分钟完成！**
