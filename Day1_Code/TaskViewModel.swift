//
//  TaskViewModel.swift
//  BrainLock
//
//  Created by 强哥 & 小七
//  Day 1: 任务管理ViewModel
//

import Foundation
import Combine

class TaskViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var tasks: [Task] = []
    @Published var ideas: [Idea] = []

    // MARK: - Computed Properties
    var totalCount: Int {
        return tasks.count
    }

    var completedCount: Int {
        return tasks.filter { $0.isCompleted }.count
    }

    var ideaCount: Int {
        return ideas.filter { !$0.isConverted }.count
    }

    var todayTasks: [Task] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!

        return tasks.filter { task in
            guard let deadline = task.deadline else { return false }
            return deadline >= today && deadline < tomorrow && !task.isCompleted
        }.sorted { task1, task2 in
            guard let d1 = task1.deadline, let d2 = task2.deadline else {
                return false
            }
            return d1 < d2
        }
    }

    // MARK: - Initialization
    init() {
        loadTasks()
        loadIdeas()
    }

    // MARK: - Task Management

    /// 创建任务
    func createTask(title: String, description: String = "", priority: Priority = .medium, deadline: Date? = nil) {
        let task = Task(
            title: title,
            description: description,
            priority: priority,
            deadline: deadline
        )
        tasks.append(task)
        saveTasks()
    }

    /// 更新任务
    func updateTask(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            saveTasks()
        }
    }

    /// 删除任务
    func deleteTask(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
    }

    /// 完成任务
    func completeTask(_ task: Task) {
        var updatedTask = task
        updatedTask.isCompleted = true
        updatedTask.status = .completed
        updateTask(updatedTask)
    }

    /// 取消完成
    func uncompleteTask(_ task: Task) {
        var updatedTask = task
        updatedTask.isCompleted = false
        updatedTask.status = .todo
        updateTask(updatedTask)
    }

    // MARK: - Idea Management

    /// 创建想法
    func createIdea(content: String, category: IdeaCategory = .other, tags: [String] = []) {
        let idea = Idea(
            content: content,
            category: category,
            tags: tags
        )
        ideas.append(idea)
        saveIdeas()
    }

    /// 删除想法
    func deleteIdea(_ idea: Idea) {
        ideas.removeAll { $0.id == idea.id }
        saveIdeas()
    }

    /// 标记想法已转换为任务
    func markIdeaConverted(_ idea: Idea, taskId: UUID) {
        if let index = ideas.firstIndex(where: { $0.id == idea.id }) {
            ideas[index].isConverted = true
            ideas[index].relatedTaskId = taskId
            saveIdeas()
        }
    }

    // MARK: - Data Persistence

    private func saveTasks() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: "tasks")
            UserDefaults.standard.synchronize()
        }
    }

    private func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: "tasks"),
           let decoded = try? JSONDecoder().decode([Task].self, from: data) {
            self.tasks = decoded
        }
    }

    private func saveIdeas() {
        if let data = try? JSONEncoder().encode(ideas) {
            UserDefaults.standard.set(data, forKey: "ideas")
            UserDefaults.standard.synchronize()
        }
    }

    private func loadIdeas() {
        if let data = UserDefaults.standard.data(forKey: "ideas"),
           let decoded = try? JSONDecoder().decode([Idea].self, from: data) {
            self.ideas = decoded
        }
    }
}
