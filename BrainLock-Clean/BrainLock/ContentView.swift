import SwiftUI

@main
struct BrainLockApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - Data Models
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
    
    init() { loadData() }
    
    func addTask(title: String) {
        tasks.append(Task(title: title))
        saveData()
    }
    
    func toggleTask(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
            saveData()
        }
    }
    
    func deleteTask(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        saveData()
    }
    
    func addIdea(content: String) {
        ideas.append(Idea(content: content))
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
            if self.remainingTime > 0 { self.remainingTime -= 1 }
            else { self.completeFocus() }
        }
    }
    
    func stopFocus() {
        timer?.invalidate()
        timer = nil
        isFocusing = false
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
        if let data = try? JSONEncoder().encode(tasks) { UserDefaults.standard.set(data, forKey: "tasks") }
        if let data = try? JSONEncoder().encode(ideas) { UserDefaults.standard.set(data, forKey: "ideas") }
        if let data = try? JSONEncoder().encode(sessions) { UserDefaults.standard.set(data, forKey: "sessions") }
    }
    
    private func loadData() {
        if let data = UserDefaults.standard.data(forKey: "tasks"), let decoded = try? JSONDecoder().decode([Task].self, from: data) { tasks = decoded }
        if let data = UserDefaults.standard.data(forKey: "ideas"), let decoded = try? JSONDecoder().decode([Idea].self, from: data) { ideas = decoded }
        if let data = UserDefaults.standard.data(forKey: "sessions"), let decoded = try? JSONDecoder().decode([FocusSession].self, from: data) { sessions = decoded }
    }
}

struct Task: Identifiable, Codable { let id: UUID; var title: String; var isCompleted: Bool; init(id: UUID = UUID(), title: String) { self.id = id; self.title = title; self.isCompleted = false } }
struct Idea: Identifiable, Codable { let id: UUID; var content: String; var isConverted: Bool; init(id: UUID = UUID(), content: String) { self.id = id; self.content = content; self.isConverted = false } }
struct FocusSession: Identifiable, Codable { let id: UUID; let startTime: Date; var duration: TimeInterval; var isCompleted: Bool }

// MARK: - ContentView
struct ContentView: View {
    @StateObject private var viewModel = AppViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel).tabItem { Image(systemName: "house.fill"); Text("首页") }.tag(0)
            TaskListView(viewModel: viewModel).tabItem { Image(systemName: "checkmark.circle"); Text("任务") }.tag(1)
            FocusView(viewModel: viewModel).tabItem { Image(systemName: "clock.fill"); Text("专注") }.tag(2)
            IdeaFreezerView(viewModel: viewModel).tabItem { Image(systemName: "lightbulb.fill"); Text("想法") }.tag(3)
        }.accentColor(.blue)
    }
}

// MARK: - HomeView
struct HomeView: View {
    @ObservedObject var viewModel: AppViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 12) {
                        StatCard(title: "今日专注", value: "\(viewModel.todayFocusMinutes)分钟", icon: "clock.fill", color: .blue)
                        StatCard(title: "完成任务", value: "\(viewModel.completedTasks)/\(viewModel.tasks.count)", icon: "checkmark.circle.fill", color: .green)
                        StatCard(title: "待整理想法", value: "\(viewModel.pendingIdeas)", icon: "lightbulb.fill", color: .orange)
                    }.padding(.horizontal)
                    
                    VStack(spacing: 12) {
                        Button(action: { viewModel.startFocus() }) {
                            HStack { Image(systemName: "play.circle.fill").font(.title2); Text("开始专注").font(.headline); Spacer(); Image(systemName: "chevron.right").foregroundColor(.secondary) }
                                .foregroundColor(.white).padding().background(Color.blue).cornerRadius(12)
                        }
                        Button(action: { viewModel.addIdea(content: "新想法") }) {
                            HStack { Image(systemName: "lightbulb.circle.fill").font(.title2); Text("记录想法").font(.headline); Spacer(); Image(systemName: "chevron.right").foregroundColor(.secondary) }
                                .foregroundColor(.white).padding().background(Color.orange).cornerRadius(12)
                        }
                    }.padding(.horizontal)
                }.padding(.vertical)
            }.navigationTitle("脑力锁")
        }
    }
}

struct StatCard: View {
    let title: String; let value: String; let icon: String; let color: Color
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) { Text(title).font(.caption).foregroundColor(.secondary); Text(value).font(.title2).fontWeight(.bold) }
            Spacer()
            Image(systemName: icon).font(.title).foregroundColor(color)
        }.padding().background(color.opacity(0.1)).cornerRadius(12)
    }
}

// MARK: - TaskListView
struct TaskListView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var showingAddTask = false
    @State private var newTaskTitle = ""
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.tasks.filter { !$0.isCompleted }) { task in
                    HStack {
                        Button(action: { viewModel.toggleTask(task) }) { Image(systemName: "circle").foregroundColor(.gray) }
                        Text(task.title).onTapGesture { viewModel.toggleTask(task) }
                        Spacer()
                    }.padding(.vertical, 4)
                }.onDelete { indexSet in
                    let tasks = viewModel.tasks.filter { !$0.isCompleted }
                    for index in indexSet { viewModel.deleteTask(tasks[index]) }
                }
                Section("已完成") {
                    ForEach(viewModel.tasks.filter { $0.isCompleted }) { task in
                        HStack {
                            Button(action: { viewModel.toggleTask(task) }) { Image(systemName: "checkmark.circle.fill").foregroundColor(.green) }
                            Text(task.title).strikethrough().foregroundColor(.secondary)
                        }
                    }
                }
            }.navigationTitle("任务列表")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(action: { showingAddTask = true }) { Image(systemName: "plus") } } }
            .alert("新建任务", isPresented: $showingAddTask) {
                TextField("任务标题", text: $newTaskTitle)
                Button("取消", role: .cancel) { newTaskTitle = "" }
                Button("添加") { if !newTaskTitle.isEmpty { viewModel.addTask(title: newTaskTitle); newTaskTitle = "" } }
            }
        }
    }
}

// MARK: - FocusView
struct FocusView: View {
    @ObservedObject var viewModel: AppViewModel
    
    var body: some View {
        NavigationView {
            VStack(spacing: 40) {
                Text("专注计时").font(.title).fontWeight(.bold)
                ZStack {
                    Circle().stroke(Color.gray.opacity(0.2), lineWidth: 20).frame(width: 250, height: 250)
                    Circle().trim(from: 0, to: viewModel.remainingTime / viewModel.focusTime).stroke(Color.blue, style: StrokeStyle(lineWidth: 20, lineCap: .round)).frame(width: 250, height: 250).rotationEffect(.degrees(-90))
                    VStack { Text(String(format: "%02d:%02d", Int(viewModel.remainingTime) / 60, Int(viewModel.remainingTime) % 60)).font(.system(size: 60, weight: .bold, design: .monospaced)); Text("剩余时间").font(.caption).foregroundColor(.secondary) }
                }
                HStack(spacing: 20) {
                    if viewModel.isFocusing {
                        Button(action: { viewModel.stopFocus() }) { Text("停止").font(.headline).frame(width: 120).padding().background(Color.red).foregroundColor(.white).cornerRadius(25) }
                        Button(action: { viewModel.completeFocus() }) { Text("完成").font(.headline).frame(width: 120).padding().background(Color.green).foregroundColor(.white).cornerRadius(25) }
                    } else {
                        Button(action: { viewModel.startFocus() }) { Text("开始专注").font(.headline).frame(width: 200).padding().background(Color.blue).foregroundColor(.white).cornerRadius(25) }
                    }
                }
                Spacer()
            }.padding()
        }
    }
}

// MARK: - IdeaFreezerView
struct IdeaFreezerView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var showingAddIdea = false
    @State private var newIdeaContent = ""
    
    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.ideas.filter { !$0.isConverted }) { idea in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(idea.content).font(.body)
                        HStack { Spacer(); Button("转为任务") { viewModel.convertIdeaToTask(idea) }.font(.caption).foregroundColor(.blue) }
                    }.padding(.vertical, 4)
                }.onDelete { indexSet in
                    let ideas = viewModel.ideas.filter { !$0.isConverted }
                    for index in indexSet { viewModel.deleteIdea(ideas[index]) }
                }
                if !viewModel.ideas.filter({ $0.isConverted }).isEmpty {
                    Section("已转换") {
                        ForEach(viewModel.ideas.filter { $0.isConverted }) { idea in
                            Text(idea.content).strikethrough().foregroundColor(.secondary)
                        }
                    }
                }
            }.navigationTitle("想法冰箱")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(action: { showingAddIdea = true }) { Image(systemName: "plus") } } }
            .alert("记录想法", isPresented: $showingAddIdea) {
                TextField("想法内容", text: $newIdeaContent)
                Button("取消", role: .cancel) { newIdeaContent = "" }
                Button("保存") { if !newIdeaContent.isEmpty { viewModel.addIdea(content: newIdeaContent); newIdeaContent = "" } }
            }
        }
    }
}
