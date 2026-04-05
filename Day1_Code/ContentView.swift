//
//  ContentView.swift
//  BrainLock
//
//  Created by 强哥 & 小七
//  Day 1: 项目搭建 + 基础框架
//

import SwiftUI

struct ContentView: View {
    // 使用TabView作为主导航
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            // Tab 1: 首页
            HomeView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("首页")
                }
                .tag(0)

            // Tab 2: 任务
            TaskListView()
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "checkmark.circle.fill" : "checkmark.circle")
                    Text("任务")
                }
                .tag(1)

            // Tab 3: 专注
            FocusView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "clock.fill" : "clock")
                    Text("专注")
                }
                .tag(2)

            // Tab 4: 想法
            IdeaFreezerView()
                .tabItem {
                    Image(systemName: selectedTab == 3 ? "lightbulb.fill" : "lightbulb")
                    Text("想法")
                }
                .tag(3)

            // Tab 5: 我的
            ProfileView()
                .tabItem {
                    Image(systemName: selectedTab == 4 ? "person.fill" : "person")
                    Text("我的")
                }
                .tag(4)
        }
        .accentColor(.blue)
    }
}

// MARK: - 首页视图
struct HomeView: View {
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var focusViewModel = FocusViewModel()

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 顶部问候
                    VStack(alignment: .leading, spacing: 8) {
                        Text("今天也要专注哦！")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(getGreeting())
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)

                    // 今日概览卡片
                    VStack(spacing: 15) {
                        // 专注时长
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("今日专注")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(focusViewModel.todayFocusMinutes)分钟")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            Spacer()
                            Image(systemName: "clock.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)

                        // 今日任务
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("今日任务")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(taskViewModel.completedCount)/\(taskViewModel.totalCount)")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.green)
                        }
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(12)

                        // 想法数量
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("待整理想法")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(taskViewModel.ideaCount)")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            Spacer()
                            Image(systemName: "lightbulb.fill")
                                .font(.title2)
                                .foregroundColor(.orange)
                        }
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)

                    // 快速操作
                    VStack(alignment: .leading, spacing: 12) {
                        Text("快速开始")
                            .font(.headline)
                            .padding(.horizontal, 20)

                        VStack(spacing: 12) {
                            // 开始专注
                            Button(action: {
                                // 跳转到专注页面
                            }) {
                                HStack {
                                    Image(systemName: "play.circle.fill")
                                        .font(.title2)
                                    Text("开始专注")
                                        .font(.body)
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.secondary)
                                }
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(12)
                            }

                            // 快速记录想法
                            Button(action: {
                                // 跳转到想法页面
                            }) {
                                HStack {
                                    Image(systemName: "lightbulb.circle.fill")
                                        .font(.title2)
                                    Text("记录想法")
                                        .font(.body)
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.secondary)
                                }
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.orange)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    // 今日任务预览
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("今日任务")
                                .font(.headline)
                            Spacer()
                            Button("查看全部") {
                                // 跳转到任务列表
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                        .padding(.horizontal, 20)

                        if taskViewModel.todayTasks.isEmpty {
                            Text("今天还没有任务")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            ForEach(taskViewModel.todayTasks.prefix(3)) { task in
                                TaskRowView(task: task)
                                    .padding(.horizontal, 20)
                            }
                        }
                    }
                }
                .padding(.vertical, 20)
            }
            .navigationTitle("脑力锁")
        }
    }

    // 根据时间返回问候语
    private func getGreeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 {
            return "早上好，新的一天开始了！"
        } else if hour < 18 {
            return "下午好，保持专注！"
        } else {
            return "晚上好，今天辛苦了！"
        }
    }
}

// MARK: - 任务列表视图
struct TaskListView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("任务列表功能开发中...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("任务列表")
        }
    }
}

// MARK: - 专注视图
struct FocusView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("专注计时器功能开发中...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("专注")
        }
    }
}

// MARK: - 想法冰箱视图
struct IdeaFreezerView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("想法冰箱功能开发中...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("想法冰箱")
        }
    }
}

// MARK: - 个人中心视图
struct ProfileView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("个人中心功能开发中...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("我的")
        }
    }
}

// MARK: - 任务行视图组件
struct TaskRowView: View {
    let task: Task

    var body: some View {
        HStack(spacing: 12) {
            // 优先级指示器
            Circle()
                .fill(priorityColor(task.priority))
                .frame(width: 8, height: 8)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body)
                    .fontWeight(.medium)

                if let deadline = task.deadline {
                    Text(deadlineText(deadline))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            // 完成状态
            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundColor(task.isCompleted ? .green : .gray)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private func priorityColor(_ priority: Priority) -> Color {
        switch priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .green
        }
    }

    private func deadlineText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return "截止: " + formatter.string(from: date)
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
