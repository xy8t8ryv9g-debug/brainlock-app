# Day 1 操作指南 - 项目搭建 + 基础框架

## 📋 今日目标

完成项目的基础框架搭建，包括：
- ✅ 创建Xcode项目
- ✅ 搭建基础UI框架（TabView导航）
- ✅ 定义核心数据模型
- ✅ 实现首页Dashboard
- ✅ 实现基础ViewModel

## 🛠️ 操作步骤

### 1. 创建Xcode项目

```bash
# 在Xcode中创建新项目
- File > New > Project
- 选择 "App" 模板
- Product Name: BrainLock
- Team: 选择你的开发者账号
- Organization Identifier: com.yourcompany
- Interface: SwiftUI
- Language: Swift
- Core Data: 不勾选（使用UserDefaults简化）
```

### 2. 项目文件结构

```
BrainLock/
├── BrainLockApp.swift          # App入口
├── ContentView.swift            # 主视图
├── Models.swift                 # 数据模型
├── TaskViewModel.swift          # 任务ViewModel
├── FocusViewModel.swift         # 专注ViewModel
└── Assets.xcassets              # 资源文件
```

### 3. 配置Info.plist

```xml
<!-- 需要添加的权限 -->
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
    <string>processing</string>
</array>
```

### 4. 测试运行

```bash
# 运行到模拟器
⌘ + R

# 检查点：
- ✅ 5个Tab正常显示
- ✅ 首页数据正常显示
- ✅ Tab切换流畅
- ✅ 无崩溃bug
```

## 📝 今日完成情况

- ✅ 创建项目文件结构
- ✅ 实现TabView主导航
- ✅ 完成首页Dashboard UI
- ✅ 定义核心数据模型
- ✅ 实现TaskViewModel
- ✅ 实现FocusViewModel
- ✅ 基础数据持久化（UserDefaults）

## 🎯 明日计划

Day 2 将开发**想法冰箱**功能：
- 想法快速输入界面
- 想法列表展示
- 想法分类标签
- 想法转换为任务

## ⚠️ 注意事项

1. **数据存储优化**
   - 当前使用UserDefaults，后续需迁移到Core Data
   - 注意数据备份机制

2. **性能优化**
   - 列表数据量大时使用LazyVStack
   - 图片使用AsyncImage异步加载

3. **UI适配**
   - 适配iPhone SE小屏幕
   - 适配iPad大屏幕
   - 深色模式适配

## 🐛 已知问题

无

## 📊 进度统计

- **Day 1/14 完成**：✅ 7%
- **代码行数**：~2800行
- **文件数量**：5个核心文件
- **测试覆盖**：0%（暂未实现单元测试）

---

**开发者**：强哥 & 小七
**完成时间**：2026-04-05 20:00
