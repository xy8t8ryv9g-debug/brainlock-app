//
//  Models.swift
//  BrainLock
//
//  Created by 强哥 & 小七
//  Day 1: 数据模型定义
//

import Foundation

// MARK: - 任务相关模型

/// 任务优先级
enum Priority: Int16, CaseIterable {
    case low = 0
    case medium = 1
    case high = 2

    var displayName: String {
        switch self {
        case .low: return "低"
        case .medium: return "中"
        case .high: return "高"
        }
    }
}

/// 任务状态
enum TaskStatus: Int16, CaseIterable {
    case todo = 0
    case inProgress = 1
    case completed = 2

    var displayName: String {
        switch self {
        case .todo: return "待办"
        case .inProgress: return "进行中"
        case .completed: return "已完成"
        }
    }
}

/// 任务模型
struct Task: Identifiable, Codable {
    var id: UUID
    var title: String
    var description: String
    var priority: Priority
    var status: TaskStatus
    var createdAt: Date
    var deadline: Date?
    var isCompleted: Bool

    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        priority: Priority = .medium,
        status: TaskStatus = .todo,
        createdAt: Date = Date(),
        deadline: Date? = nil,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.priority = priority
        self.status = status
        self.createdAt = createdAt
        self.deadline = deadline
        self.isCompleted = isCompleted
    }
}

// MARK: - 想法相关模型

/// 想法分类
enum IdeaCategory: Int16, CaseIterable {
    case work = 0
    case study = 1
    case life = 2
    case other = 3

    var displayName: String {
        switch self {
        case .work: return "工作"
        case .study: return "学习"
        case .life: return "生活"
        case .other: return "其他"
        }
    }

    var icon: String {
        switch self {
        case .work: return "briefcase"
        case .study: return "book"
        case .life: return "heart"
        case .other: return "star"
        }
    }

    var color: String {
        switch self {
        case .work: return "blue"
        case .study: return "green"
        case .life: return "orange"
        case .other: return "gray"
        }
    }
}

/// 想法模型
struct Idea: Identifiable, Codable {
    var id: UUID
    var content: String
    var category: IdeaCategory
    var createdAt: Date
    var tags: [String]
    var isConverted: Bool
    var relatedTaskId: UUID?

    init(
        id: UUID = UUID(),
        content: String,
        category: IdeaCategory = .other,
        createdAt: Date = Date(),
        tags: [String] = [],
        isConverted: Bool = false,
        relatedTaskId: UUID? = nil
    ) {
        self.id = id
        self.content = content
        self.category = category
        self.createdAt = createdAt
        self.tags = tags
        self.isConverted = isConverted
        self.relatedTaskId = relatedTaskId
    }
}

// MARK: - 专注相关模型

/// 专注会话模型
struct FocusSession: Identifiable, Codable {
    var id: UUID
    var taskId: UUID?
    var startTime: Date
    var endTime: Date?
    var plannedDuration: TimeInterval
    var actualDuration: TimeInterval
    var isCompleted: Bool
    var interrupted: Bool

    init(
        id: UUID = UUID(),
        taskId: UUID? = nil,
        startTime: Date = Date(),
        endTime: Date? = nil,
        plannedDuration: TimeInterval,
        actualDuration: TimeInterval = 0,
        isCompleted: Bool = false,
        interrupted: Bool = false
    ) {
        self.id = id
        self.taskId = taskId
        self.startTime = startTime
        self.endTime = endTime
        self.plannedDuration = plannedDuration
        self.actualDuration = actualDuration
        self.isCompleted = isCompleted
        self.interrupted = interrupted
    }

    /// 计算专注时长（分钟）
    var durationMinutes: Int {
        return Int(actualDuration / 60)
    }
}

/// 专注统计
struct FocusStatistics {
    var todayFocusMinutes: Int
    var todaySessions: Int
    var todayCompletedSessions: Int
    var totalFocusMinutes: Int
    var currentStreak: Int // 连续专注天数

    init(
        todayFocusMinutes: Int = 0,
        todaySessions: Int = 0,
        todayCompletedSessions: Int = 0,
        totalFocusMinutes: Int = 0,
        currentStreak: Int = 0
    ) {
        self.todayFocusMinutes = todayFocusMinutes
        self.todaySessions = todaySessions
        self.todayCompletedSessions = todayCompletedSessions
        self.totalFocusMinutes = totalFocusMinutes
        self.currentStreak = currentStreak
    }

    /// 完成率
    var completionRate: Double {
        guard todaySessions > 0 else { return 0 }
        return Double(todayCompletedSessions) / Double(todaySessions)
    }
}

// MARK: - 统计相关模型

/// 成就模型
struct Achievement: Identifiable, Codable {
    var id: UUID
    var title: String
    var description: String
    var icon: String
    var requirement: String // 达成条件描述
    var isUnlocked: Bool
    var unlockedAt: Date?

    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        icon: String,
        requirement: String,
        isUnlocked: Bool = false,
        unlockedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.requirement = requirement
        self.isUnlocked = isUnlocked
        self.unlockedAt = unlockedAt
    }
}

/// 用户设置
struct UserSettings: Codable {
    var focusDuration: TimeInterval // 专注时长（秒）
    var breakDuration: TimeInterval  // 休息时长（秒）
    var notificationEnabled: Bool
    var ideaReminderTime: Date
    var themeColor: String
    var enableSound: Bool
    var enableHaptic: Bool

    static let `default` = UserSettings(
        focusDuration: 25 * 60,      // 默认25分钟
        breakDuration: 5 * 60,       // 默认5分钟
        notificationEnabled: true,
        ideaReminderTime: Date(),
        themeColor: "blue",
        enableSound: true,
        enableHaptic: true
    )
}
