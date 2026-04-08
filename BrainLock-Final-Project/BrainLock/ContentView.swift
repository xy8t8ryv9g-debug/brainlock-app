import SwiftUI

// MARK: - Data Models
class AppViewModel: ObservableObject {
    @Published var tasks: [Task] = []
    @Published var ideas: [Idea] = []
    @Published var sessions: [FocusSession] = []
    @Published var isFocusing = false
    @Published var wasCompleted = false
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
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        tasks.append(Task(title: t))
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
        let t = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        ideas.insert(Idea(content: t), at: 0)
        saveData()
    }

    func convertIdeaToTask(_ idea: Idea) {
        guard !idea.isConverted else { return }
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
        wasCompleted = false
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
        wasCompleted = false
        remainingTime = focusTime
    }

    func completeFocus() {
        timer?.invalidate()
        timer = nil
        isFocusing = false
        wasCompleted = true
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
            HomeView(
                viewModel: viewModel,
                onStartFocus: { selectedTab = 2 },
                onRecordIdea: { selectedTab = 3 }
            )
            .tabItem { Image(systemName: "house.fill"); Text("首页") }
            .tag(0)

            TaskListView(viewModel: viewModel)
                .tabItem { Image(systemName: "checkmark.circle"); Text("任务") }
                .tag(1)

            FocusView(viewModel: viewModel)
                .tabItem { Image(systemName: "clock.fill"); Text("专注") }
                .tag(2)

            IdeaFreezerView(viewModel: viewModel)
                .tabItem { Image(systemName: "lightbulb.fill"); Text("想法") }
                .tag(3)
        }
        .accentColor(.blue)
    }
}

// MARK: - HomeView
struct HomeView: View {
    @ObservedObject var viewModel: AppViewModel
    var onStartFocus: () -> Void = {}
    var onRecordIdea: () -> Void = {}

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 12) {
                        StatCard(title: "今日专注", value: "\(viewModel.todayFocusMinutes)分钟", icon: "clock.fill", color: .blue)
                        StatCard(title: "完成任务", value: "\(viewModel.completedTasks)/\(viewModel.tasks.count)", icon: "checkmark.circle.fill", color: .green)
                        StatCard(title: "待整理想法", value: "\(viewModel.pendingIdeas)", icon: "lightbulb.fill", color: .orange)
                    }
                    .padding(.horizontal)

                    VStack(spacing: 12) {
                        Button(action: {
                            viewModel.startFocus()
                            onStartFocus()
                        }) {
                            HStack {
                                Image(systemName: "play.circle.fill").font(.title2)
                                Text("开始专注").font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundColor(.white.opacity(0.7))
                            }
                            .foregroundColor(.white).padding().background(Color.blue).cornerRadius(12)
                        }

                        Button(action: onRecordIdea) {
                            HStack {
                                Image(systemName: "lightbulb.circle.fill").font(.title2)
                                Text("记录想法").font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundColor(.white.opacity(0.7))
                            }
                            .foregroundColor(.white).padding().background(Color.orange).cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("脑力锁")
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
                if viewModel.tasks.filter({ !$0.isCompleted }).isEmpty && viewModel.tasks.filter({ $0.isCompleted }).isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "checklist").font(.largeTitle).foregroundColor(.gray)
                        Text("任务列表为空").foregroundColor(.secondary)
                        Text("从想法冰箱转换灵感，或点击+添加").font(.caption).foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 40).listRowBackground(Color.clear)
                }

                ForEach(viewModel.tasks.filter { !$0.isCompleted }) { task in
                    HStack {
                        Button(action: { viewModel.toggleTask(task) }) {
                            Image(systemName: "circle").foregroundColor(.gray).font(.title3)
                        }
                        Text(task.title).padding(.leading, 4)
                        Spacer()
                    }
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                    .onTapGesture { viewModel.toggleTask(task) }
                }
                .onDelete { indexSet in
                    let pending = viewModel.tasks.filter { !$0.isCompleted }
                    for index in indexSet { viewModel.deleteTask(pending[index]) }
                }

                if !viewModel.tasks.filter({ $0.isCompleted }).isEmpty {
                    Section("已完成") {
                        ForEach(viewModel.tasks.filter { $0.isCompleted }) { task in
                            HStack {
                                Button(action: { viewModel.toggleTask(task) }) {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(.green).font(.title3)
                                }
                                Text(task.title).strikethrough().foregroundColor(.secondary).padding(.leading, 4)
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete { indexSet in
                            let completed = viewModel.tasks.filter { $0.isCompleted }
                            for index in indexSet { viewModel.deleteTask(completed[index]) }
                        }
                    }
                }
            }
            .navigationTitle("任务列表")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTask = true }) { Image(systemName: "plus") }
                }
            }
            .alert("新建任务", isPresented: $showingAddTask) {
                TextField("输入任务内容", text: $newTaskTitle)
                Button("取消", role: .cancel) { newTaskTitle = "" }
                Button("添加") {
                    viewModel.addTask(title: newTaskTitle)
                    newTaskTitle = ""
                }
            } message: { Text("把要做的事情写下来") }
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

                if viewModel.wasCompleted {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 60)).foregroundColor(.green)
                        Text("太棒了！专注完成！").font(.headline).foregroundColor(.green)
                        Text("今日已专注 \(viewModel.todayFocusMinutes) 分钟").font(.subheadline).foregroundColor(.secondary)
                    }
                    .padding().background(Color.green.opacity(0.1)).cornerRadius(16)
                    .transition(.scale.combined(with: .opacity))
                }

                ZStack {
                    Circle().stroke(Color.gray.opacity(0.2), lineWidth: 20).frame(width: 250, height: 250)
                    Circle().trim(from: 0, to: viewModel.remainingTime / viewModel.focusTime)
                        .stroke(Color.blue, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .frame(width: 250, height: 250).rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: viewModel.remainingTime)
                    VStack {
                        Text(String(format: "%02d:%02d", Int(viewModel.remainingTime) / 60, Int(viewModel.remainingTime) % 60))
                            .font(.system(size: 60, weight: .bold, design: .monospaced))
                        Text(viewModel.isFocusing ? "专注中..." : "准备开始").font(.caption).foregroundColor(.secondary)
                    }
                }

                HStack(spacing: 20) {
                    if viewModel.isFocusing {
                        Button(action: { viewModel.stopFocus() }) {
                            VStack(spacing: 4) {
                                Text("放弃").font(.headline)
                                Text("不记录本次专注").font(.caption2).foregroundColor(.white.opacity(0.7))
                            }
                            .frame(width: 110).padding().background(Color.gray).foregroundColor(.white).cornerRadius(25)
                        }
                        Button(action: { viewModel.completeFocus() }) {
                            VStack(spacing: 4) {
                                Text("完成").font(.headline)
                                Text("提前结束并记录").font(.caption2).foregroundColor(.white.opacity(0.7))
                            }
                            .frame(width: 110).padding().background(Color.green).foregroundColor(.white).cornerRadius(25)
                        }
                    } else {
                        Button(action: { viewModel.startFocus() }) {
                            HStack {
                                Image(systemName: "play.circle.fill")
                                Text("开始专注")
                            }
                            .font(.headline).frame(width: 200).padding().background(Color.blue).foregroundColor(.white).cornerRadius(25)
                        }
                    }
                }
                Spacer()
            }
            .padding()
        }
    }
}

// MARK: - IdeaFreezerView
struct IdeaFreezerView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var newIdeaText = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 顶部输入区域
                VStack(spacing: 12) {
                    HStack {
                        TextField("写下你的想法...", text: $newIdeaText)
                            .textFieldStyle(.roundedBorder)
                        Button(action: saveIdea) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.orange)
                                .disabled(newIdeaText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                    Text("专注时突然想到的事，先记在这里，稍后再整理成任务")
                        .font(.caption).foregroundColor(.secondary)
                }
                .padding()
                .background(Color.orange.opacity(0.05))

                Divider()

                if viewModel.ideas.isEmpty {
                    // 空状态
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "lightbulb").font(.system(size: 60)).foregroundColor(.orange.opacity(0.5))
                        Text("想法冰箱是空的").font(.headline).foregroundColor(.secondary)
                        Text("在上方输入框记录你的灵感").font(.subheadline).foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    List {
                        // 待处理想法
                        if !viewModel.ideas.filter({ !$0.isConverted }).isEmpty {
                            Section("待整理想法") {
                                ForEach(viewModel.ideas.filter { !$0.isConverted }) { idea in
                                    IdeaRowView(idea: idea, onConvert: {
                                        viewModel.convertIdeaToTask(idea)
                                        alertMessage = "「\(idea.content)」已转为任务，去任务页面看看吧！"
                                        showingAlert = true
                                    }, onDelete: {
                                        viewModel.deleteIdea(idea)
                                    })
                                }
                                .onDelete { indexSet in
                                    let pending = viewModel.ideas.filter { !$0.isConverted }
                                    for index in indexSet { viewModel.deleteIdea(pending[index]) }
                                }
                            }
                        }

                        // 已转换想法
                        if !viewModel.ideas.filter({ $0.isConverted }).isEmpty {
                            Section("已转为任务") {
                                ForEach(viewModel.ideas.filter({ $0.isConverted })) { idea in
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                        Text(idea.content)
                                            .strikethrough().foregroundColor(.secondary)
                                        Spacer()
                                        Button(action: { viewModel.deleteIdea(idea) }) {
                                            Image(systemName: "trash").foregroundColor(.red.opacity(0.7))
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("想法冰箱")
            .alert("提示", isPresented: $showingAlert) {
                Button("好的", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
        }
    }

    private func saveIdea() {
        let text = newIdeaText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        viewModel.addIdea(content: text)
        newIdeaText = ""
    }
}

// MARK: - IdeaRowView
struct IdeaRowView: View {
    let idea: Idea
    var onConvert: () -> Void
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(idea.content)
                .font(.body)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.08))
                .cornerRadius(8)

            HStack {
                Spacer()
                Button(action: onConvert) {
                    Label("转为任务", systemImage: "arrow.right.circle.fill")
                        .font(.subheadline)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .controlSize(.small)

                Button(action: onDelete) {
                    Label("删除", systemImage: "trash")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .controlSize(.small)
            }
        }
        .padding(.vertical, 4)
    }
}
