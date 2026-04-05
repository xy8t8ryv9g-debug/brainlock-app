//
//  FocusViewModel.swift
//  BrainLock
//
//  Created by 强哥 & 小七
//  Day 1: 专注计时ViewModel
//

import Foundation
import Combine

class FocusViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var isFocusing: Bool = false
    @Published var remainingTime: TimeInterval = 25 * 60 // 默认25分钟
    @Published var currentSession: FocusSession?
    @Published var statistics: FocusStatistics = FocusStatistics()

    // MARK: - Settings
    private var focusDuration: TimeInterval = 25 * 60
    private var breakDuration: TimeInterval = 5 * 60

    // MARK: - Timer
    private var timer: Timer?
    private var startTime: Date?

    // MARK: - Computed Properties
    var remainingMinutes: Int {
        return Int(remainingTime) / 60
    }

    var remainingSeconds: Int {
        return Int(remainingTime) % 60
    }

    var todayFocusMinutes: Int {
        return statistics.todayFocusMinutes
    }

    var completionRate: Double {
        return statistics.completionRate
    }

    // MARK: - Initialization
    init() {
        loadSettings()
        loadStatistics()
        loadTodaySessions()
    }

    // MARK: - Focus Control

    /// 开始专注
    func startFocus(taskId: UUID? = nil) {
        guard !isFocusing else { return }

        isFocusing = true
        remainingTime = focusDuration
        startTime = Date()

        currentSession = FocusSession(
            taskId: taskId,
            startTime: Date(),
            plannedDuration: focusDuration
        )

        startTimer()
    }

    /// 暂停专注
    func pauseFocus() {
        guard isFocusing else { return }

        stopTimer()
        isFocusing = false

        // 保存当前进度
        if var session = currentSession {
            session.actualDuration = focusDuration - remainingTime
            session.interrupted = true
            saveSession(session)
        }
    }

    /// 完成专注
    func completeFocus() {
        guard isFocusing else { return }

        stopTimer()
        isFocusing = false

        // 保存完成的会话
        if var session = currentSession {
            session.endTime = Date()
            session.actualDuration = focusDuration - remainingTime
            session.isCompleted = true
            saveSession(session)

            // 更新统计
            updateStatistics(with: session)
        }

        currentSession = nil
        remainingTime = focusDuration
    }

    /// 开始休息
    func startBreak() {
        guard !isFocusing else { return }

        isFocusing = true
        remainingTime = breakDuration

        startTimer()
    }

    /// 取消专注
    func cancelFocus() {
        stopTimer()
        isFocusing = false
        currentSession = nil
        remainingTime = focusDuration
    }

    // MARK: - Timer Management

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }

            if self.remainingTime > 0 {
                self.remainingTime -= 1
            } else {
                self.timer?.invalidate()
                self.timer = nil
                self.isFocusing = false

                // 时间到，自动完成
                if let session = self.currentSession {
                    var completedSession = session
                    completedSession.endTime = Date()
                    completedSession.actualDuration = session.plannedDuration
                    completedSession.isCompleted = true
                    self.saveSession(completedSession)
                    self.updateStatistics(with: completedSession)
                }
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Data Persistence

    private func saveSession(_ session: FocusSession) {
        var sessions = loadSessions()
        sessions.append(session)

        if let data = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(data, forKey: "focusSessions")
            UserDefaults.standard.synchronize()
        }
    }

    private func loadSessions() -> [FocusSession] {
        if let data = UserDefaults.standard.data(forKey: "focusSessions"),
           let decoded = try? JSONDecoder().decode([FocusSession].self, from: data) {
            return decoded
        }
        return []
    }

    private func loadTodaySessions() {
        let sessions = loadSessions()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!

        let todaySessions = sessions.filter { session in
            return session.startTime >= today && session.startTime < tomorrow
        }

        let totalMinutes = todaySessions.reduce(0) { $0 + $1.durationMinutes }
        let completedCount = todaySessions.filter { $0.isCompleted }.count

        statistics.todayFocusMinutes = totalMinutes
        statistics.todaySessions = todaySessions.count
        statistics.todayCompletedSessions = completedCount
    }

    private func updateStatistics(with session: FocusSession) {
        if session.isCompleted {
            statistics.todayFocusMinutes += session.durationMinutes
            statistics.todayCompletedSessions += 1
            statistics.todaySessions += 1
            statistics.totalFocusMinutes += session.durationMinutes
        }

        saveStatistics()
    }

    private func saveStatistics() {
        if let data = try? JSONEncoder().encode(statistics) {
            UserDefaults.standard.set(data, forKey: "focusStatistics")
            UserDefaults.standard.synchronize()
        }
    }

    private func loadStatistics() {
        if let data = UserDefaults.standard.data(forKey: "focusStatistics"),
           let decoded = try? JSONDecoder().decode(FocusStatistics.self, from: data) {
            self.statistics = decoded
        }
    }

    private func loadSettings() {
        if let data = UserDefaults.standard.data(forKey: "userSettings"),
           let settings = try? JSONDecoder().decode(UserSettings.self, from: data) {
            self.focusDuration = settings.focusDuration
            self.breakDuration = settings.breakDuration
        }
    }
}
