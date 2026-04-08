//
//  ContentView.swift - 完整MVP版本
//  BrainLock
//
//  Created by 强哥 & 小七
//  极速开发版 - Day 1 完整功能
//

import SwiftUI

// MARK: - 数据模型
enum Priority: Int, CaseIterable { case low, medium, high }
enum TaskStatus: Int, CaseIterable { case todo, inProgress, completed }
enum IdeaCategory: Int, CaseIterable { case work, study, life, other }

struct Task: Identifiable, Codable {
    let id: UUID
    var title: String
    var description: String
    var priority: Priority
    var status: TaskStatus
    var createdAt: Date
    var deadline: Date?
    var isCompleted: Bool
    
    init(id: UUID = UUID(), title: String, description: String = "", priority: Priority = .medium, deadline: Date? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.priority = priority
        self.status = .todo
        self.createdAt = Date()
        self.deadline = deadline
        self.isCompleted = false
    }
}

struct Idea: Identifiable, Codable {
    let id: UUID
    var content: String
    var category: IdeaCategory
    var createdAt: Date
    var isConverted: Bool
    
    init(id: UUID = UUID(), content: String, category: IdeaCategory = .other) {
        self.id = id
        self.content = content
        self.category = category
        self.createdAt = Date()
        self.isConverted = false
    }
}

struct FocusSession: Identifiable, Codable {
    let id: UUID
    let startTime: Date
    var duration: TimeInterval
    var isCompleted: Bool
}

// MARK: - ViewModel
class AppViewModel: ObservableObject {
    @Published var tasks: [Task] = []
    @Published var ideas: [Idea] = []
    @Published var sessions: [FocusSession] = []
    @Published var isFocusing = false
    @Published var focusTime: TimeInterval = 25 * 60
    @Published var remainingTime: TimeInterval = 25 * 60
    
    private var timer: Timer?
    
    var todayFocusMinutes: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return sessions.filter { $0.startTime >= today }.reduce(0) { $0 + Int($1.duration / 60) }
    }
    
    var completedTasks: Int { tasks.filter { $0.isCompleted }.count }
    var pendingIdeas: Int { ideas.filter { !$0.isConverted }.count }
    var todayTasks: [Task] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        return tasks.filter { task in
            guard let deadline = task.deadline else { return false }
            return deadline >= today && deadline < tomorrow && !task.isCompleted
        }
    }
    
    init() {
        loadData()
    }
    
    func addTask(title: String, priority: Priority = .medium, deadline: Date? = nil) {
        tasks.append(Task(title: title, priority: priority, deadline: deadline))
        saveData()
    }
    
    func toggleTask(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
            tasks[index].status = tasks[index].isCompleted ? .completed : .todo
            saveData()
        }
    }
    
    func deleteTask(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        saveData()
    }
    
    func addIdea(content: String, category: IdeaCategory = .other) {
        ideas.append(Idea(content: content, category: category))
        saveData()
    }
    
    func convertIdeaToTask(_ idea: Idea) {
        addTask(title: idea.content)
        if let index = ideas.firstIndex(where: { $0.id == idea.id }) {
            ideas[index].isConverted = true
            saveData()
        }
    }
    
    func deleteIdea(_ idea: Idea) {
        ideas.removeAll { $0.id == idea.id }
        saveData()
    }
    
    func startFocus() {
        isFocusing = true
        remainingTime = focusTime
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.remainingTime > 0 {
                self.remainingTime -= 1
            } else {
                self.completeFocus()
            }
        }
    }
    
    func stopFocus() {
        timer?.invalidate()
        timer = nil
        isFocusing = false
        
        let duration = focusTime - remainingTime
        if duration > 60 {
            sessions.append(FocusSession(id: UUID(), startTime: Date(), duration: duration, isCompleted: false))
            saveData()
        }
        
        remainingTime = focusTime
    }
    
    func completeFocus() {
        timer?.invalidate()
        timer = nil
        isFocusing = false
        
        sessions.append(FocusSession(id: UUID(), startTime: Date(), duration: focusTime, isCompleted: true))
        saveData()
        
        remainingTime = focusTime
    }
    
    private func saveData() {
        if let tasksData = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(tasksData, forKey: "tasks")
        }
        if let ideasData = try? JSONEncoder().encode(ideas) {
            UserDefaults.standard.set(ideasData, forKey: "ideas")
        }
        if let sessionsData = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(sessionsData, forKey: "sessions")
        }
        UserDefaults.standard.synchronize()
    }
    
    private func loadData() {
        if let tasksData = UserDefaults.standard.data(forKey: "tasks"),
           let decoded = try? JSONDecoder().decode([Task].self, from: tasksData) {
            tasks = decoded
        }
        if let ideasData = UserDefaults.standard.data(forKey: "ideas"),
           let decoded = try? JSONDecoder().decode([Idea].self, from: ideasData) {
            ideas = decoded
        }
        if let sessionsData = UserDefaults.standard.data(forKey: "sessions"),
           let decoded = try? JSONDecoder().decode([FocusSession].self, from: sessionsData) {
            sessions = decoded
        }
    }
}

// MARK: - 主视图
struct ContentView: View {
    @StateObject private var viewModel = AppViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel)
                .tabItem { Image(systemName: selectedTab == 0 ? "house.fill" : "house"); Text("首页") }
                .tag(0)
            
            TaskListView(viewModel: viewModel)
                .tabItem { Image(systemName: selectedTab == 1 ? "checkmark.circle.fill" : "checkmark.circle"); Text("任务") }
                .tag(1)
            
            FocusView(viewModel: viewModel)
                .tabItem { Image(systemName: selectedTab == 2 ? "clock.fill" : "clock"); Text("专注") }
                .tag(2)
            
            IdeaFreezerView(viewModel: viewModel)
                .tabItem { Image(systemName: selectedTab == 3 ? "lightbulb.fill" : "lightbulb"); Text("想法") }
                .tag(3)
        }
        .accentColor(.blue)
    }
}

// MARK: - 首页
struct HomeView: View {
    @ObservedObject var viewModel: AppViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 统计卡片
                    VStack(spacing: 12) {
                        StatCard(title: "今日专注", value: "\(viewModel.todayFocusMinutes)分钟", icon: "clock.fill", color: .blue)
                        StatCard(title: "完成任务", value: "\(viewModel.completedTasks)/\(viewModel.tasks.count)", icon: "checkmark.circle.fill", color: .green)
                        StatCard(title: "待整理想法", value: "\(viewModel.pendingIdeas)", icon: "lightbulb.fill", color: .orange)
                    }
                    .padding(.horizontal)
                    
                    // 快速操作
                    VStack(spacing: 12) {
                        QuickActionButton(title: "开始专注", icon: "play.circle.fill", color: .blue)
                        QuickActionButton(title: "记录想法", icon: "lightbulb.circle.fill", color: .orange)
                    }
                    .padding(.horizontal)
                    
                    // 今日任务
                    VStack(alignment: .leading, spacing: 12) {
                        Text("今日任务").font(.headline).padding(.horizontal)
                        
                        if viewModel.todayTasks.isEmpty {
                            Text("今天没有任务").foregroundColor(.secondary).frame(maxWidth: .infinity).padding()
                        } else {
                            ForEach(viewModel.todayTasks) { task in
                                TaskRow(task: task, onToggle: { viewModel.toggleTask(task) })
                                    .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("脑力锁")
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.caption).foregroundColor(.secondary)
                Text(value).font(.title2).fontWeight(.bold)
            }
            Spacer()
            Image(systemName: icon).font(.title).foregroundColor(color)
        }
        .padding().background(color.opacity(0.1)).cornerRadius(12)
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon).font(.title2)
            Text(title).font(.headline)
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(.secondary)
        }
        .foregroundColor(.white).padding().background(color).cornerRadius(12)
    }
}

struct TaskRow: View {
    let task: Task
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(task.isCompleted ? .green : .gray)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title).font(.body).strikethrough(task.isCompleted)
                if let deadline = task.deadline {
                    Text(deadline, style: .time).font(.caption).foregroundColor(.secondary)
                }
            }
            Spacer()
        }
        .padding().background(Color(.systemGray6)).cornerRadius(12)
    }
}

// MARK: - 任务列表
struct TaskListView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var showingAddTask = false
    @State private var newTaskTitle = ""
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.tasks.filter { !$0.isCompleted }) { task in
                    TaskRow(task: task, onToggle: { viewModel.toggleTask(task) })
                }
                .onDelete { indexSet in
                    let tasks = viewModel.tasks.filter { !$0.isCompleted }
                    for index in indexSet {
                        viewModel.deleteTask(tasks[index])
                    }
                }
                
                Section("已完成") {
                    ForEach(viewModel.tasks.filter { $0.isCompleted }) { task in
                        TaskRow(task: task, onToggle: { viewModel.toggleTask(task) })
                    }
                }
            }
            .navigationTitle("任务列表")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTask = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTask) {
                NavigationView {
                    Form {
                        TextField("任务标题", text: $newTaskTitle)
                    }
                    .navigationTitle("新建任务")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("取消") { showingAddTask = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("添加") {
                                if !newTaskTitle.isEmpty {
                                    viewModel.addTask(title: newTaskTitle)
                                    newTaskTitle = ""
                                    showingAddTask = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 专注计时
struct FocusView: View {
    @ObservedObject var viewModel: AppViewModel
    
    private var minutes: Int { Int(viewModel.remainingTime) / 60 }
    private var seconds: Int { Int(viewModel.remainingTime) % 60 }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 40) {
                Text("专注计时")
                    .font(.title)
                    .fontWeight(.bold)
                
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                        .frame(width: 250, height: 250)
                    
                    Circle()
                        .trim(from: 0, to: viewModel.remainingTime / viewModel.focusTime)
                        .stroke(Color.blue, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .frame(width: 250, height: 250)
                        .rotationEffect(.degrees(-90))
                    
                    VStack {
                        Text(String(format: "%02d:%02d", minutes, seconds))
                            .font(.system(size: 60, weight: .bold, design: .monospaced))
                        Text("剩余时间")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                HStack(spacing: 20) {
                    if viewModel.isFocusing {
                        Button(action: { viewModel.stopFocus() }) {
                            Text("停止").font(.headline).frame(width: 120).padding()
                                .background(Color.red).foregroundColor(.white).cornerRadius(25)
                        }
                        Button(action: { viewModel.completeFocus() }) {
                            Text("完成").font(.headline).frame(width: 120).padding()
                                .background(Color.green).foregroundColor(.white).cornerRadius(25)
                        }
                    } else {
                        Button(action: { viewModel.startFocus() }) {
                            Text("开始专注").font(.headline).frame(width: 200).padding()
                                .background(Color.blue).foregroundColor(.white).cornerRadius(25)
                        }
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("专注")
        }
    }
}

// MARK: - 想法冰箱
struct IdeaFreezerView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var showingAddIdea = false
    @State private var newIdeaContent = ""
    @State private var selectedCategory: IdeaCategory = .other
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.ideas.filter { !$0.isConverted }) { idea in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(idea.content).font(.body)
                        HStack {
                            Label(categoryName(idea.category), systemImage: categoryIcon(idea.category))
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            Button("转为任务") {
                                viewModel.convertIdeaToTask(idea)
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .onDelete { indexSet in
                    let ideas = viewModel.ideas.filter { !$0.isConverted }
                    for index in indexSet {
                        viewModel.deleteIdea(ideas[index])
                    }
                }
                
                if !viewModel.ideas.filter({ $0.isConverted }).isEmpty {
                    Section("已转换") {
                        ForEach(viewModel.ideas.filter { $0.isConverted }) { idea in
                            Text(idea.content).strikethrough().foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("想法冰箱")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddIdea = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddIdea) {
                NavigationView {
                    Form {
                        TextField("记录你的想法...", text: $newIdeaContent)
                        Picker("分类", selection: $selectedCategory) {
                            Text("工作").tag(IdeaCategory.work)
                            Text("学习").tag(IdeaCategory.study)
                            Text("生活").tag(IdeaCategory.life)
                            Text("其他").tag(IdeaCategory.other)
                        }
                    }
                    .navigationTitle("记录想法")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("取消") { showingAddIdea = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("保存") {
                                if !newIdeaContent.isEmpty {
                                    viewModel.addIdea(content: newIdeaContent, category: selectedCategory)
                                    newIdeaContent = ""
                                    selectedCategory = .other
                                    showingAddIdea = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func categoryName(_ category: IdeaCategory) -> String {
        switch category {
        case .work: return "工作"
        case .study: return "学习"
        case .life: return "生活"
        case .other: return "其他"
        }
    }
    
    private func categoryIcon(_ category: IdeaCategory) -> String {
        switch category {
        case .work: return "briefcase"
        case .study: return "book"
        case .life: return "heart"
        case .other: return "star"
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
