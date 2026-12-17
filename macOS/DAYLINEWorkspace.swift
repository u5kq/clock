import SwiftUI
import AppKit

struct DAYLINETask: Identifiable, Codable {
    var id = UUID()
    var title: String
    var detail: String = ""
    var dueDate: Date?
    var isDone = false
    var createdAt = Date()
}

struct DAYLINEAgendaItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var startAt: Date
    var note: String = ""
}

struct DAYLINEFocusRecord: Identifiable, Codable {
    var id = UUID()
    var startedAt: Date
    var duration: TimeInterval
}

private struct DAYLINEPortableTask: Codable {
    var id: String
    var title: String
    var day: String
    var done: Bool
    var detail: String?
}

private struct DAYLINEPortableEvent: Codable {
    var id: String
    var day: String
    var start: String
    var title: String
    var duration: Int
    var note: String?
}

private struct DAYLINEPortableSession: Codable {
    var id: String
    var title: String
    var start: Double
    var minutes: Int
}

private struct DAYLINEInterchange: Codable {
    var schemaVersion: Int?
    var appVersion: String?
    var createdAt: String?
    var timezone: String?
    var locale: String?
    var tasks: [DAYLINEPortableTask]
    var events: [DAYLINEPortableEvent]
    var sessions: [DAYLINEPortableSession]
    var notes: [String]?
    var alarms: [String]?
    var theme: String?
    var privacy: Bool?
}

private struct DAYLINEBackup: Codable {
    var schemaVersion = 1
    var exportedAt = Date()
    var tasks: [DAYLINETask]
    var agenda: [DAYLINEAgendaItem]
    var focusRecords: [DAYLINEFocusRecord]
}

@MainActor
final class DAYLINEStore: ObservableObject {
    @Published var tasks: [DAYLINETask] = [] { didSet { persist() } }
    @Published var agenda: [DAYLINEAgendaItem] = [] { didSet { persist() } }
    @Published var focusRecords: [DAYLINEFocusRecord] = [] { didSet { persist() } }

    private let fileURL: URL

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let folder = base.appendingPathComponent("DAYLINE", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        fileURL = folder.appendingPathComponent("workspace.json")
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let data = try? Data(contentsOf: fileURL),
           let backup = try? decoder.decode(DAYLINEBackup.self, from: data),
           backup.schemaVersion == 1 {
            tasks = backup.tasks
            agenda = backup.agenda
            focusRecords = backup.focusRecords
        }
    }

    func addTask(_ title: String, detail: String = "", dueDate: Date? = nil) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        tasks.insert(DAYLINETask(title: clean, detail: detail, dueDate: dueDate), at: 0)
    }

    func toggleTask(_ task: DAYLINETask) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isDone.toggle()
    }

    func deleteTask(_ task: DAYLINETask) {
        tasks.removeAll { $0.id == task.id }
    }

    func addAgenda(_ title: String, date: Date, note: String = "") {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        agenda.append(DAYLINEAgendaItem(title: clean, startAt: date, note: note))
        agenda.sort { $0.startAt < $1.startAt }
    }

    func deleteAgenda(_ item: DAYLINEAgendaItem) {
        agenda.removeAll { $0.id == item.id }
    }

    func addFocusRecord(startedAt: Date, duration: TimeInterval) {
        guard duration >= 60 else { return }
        focusRecords.insert(DAYLINEFocusRecord(startedAt: startedAt, duration: duration), at: 0)
    }

    func exportBackup() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "DAYLINE-backup.json"
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try JSONEncoder.pretty.encode(makeInterchange())
            try data.write(to: url, options: .atomic)
        } catch {
            showFileError("バックアップを書き出せませんでした", error: error)
        }
    }

    func importBackup() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let imported: ([DAYLINETask], [DAYLINEAgendaItem], [DAYLINEFocusRecord])
            if let shared = try? decoder.decode(DAYLINEInterchange.self, from: data),
               shared.schemaVersion == nil || shared.schemaVersion == 1 {
                imported = importSharedData(shared)
            } else {
                let backup = try decoder.decode(DAYLINEBackup.self, from: data)
                guard backup.schemaVersion == 1 else {
                    showFileError("対応していないバックアップ形式です", error: nil)
                    return
                }
                imported = (backup.tasks, backup.agenda, backup.focusRecords)
            }
            let alert = NSAlert()
            alert.messageText = "現在のデータを置き換えますか？"
            alert.informativeText = "インポートすると、現在のタスク・予定・集中記録がバックアップ内の内容に置き換わります。先に現在のデータをエクスポートしてください。Web版のDAYLINEバックアップも読み込めます。"
            alert.addButton(withTitle: "置き換える")
            alert.addButton(withTitle: "キャンセル")
            guard alert.runModal() == .alertFirstButtonReturn else { return }
            tasks = imported.0
            agenda = imported.1
            focusRecords = imported.2
        } catch {
            showFileError("バックアップを読み込めませんでした", error: error)
        }
    }

    private func makeBackup() -> DAYLINEBackup {
        DAYLINEBackup(tasks: tasks, agenda: agenda, focusRecords: focusRecords)
    }

    private func makeInterchange() -> DAYLINEInterchange {
        let dayFormatter = DateFormatter()
        dayFormatter.locale = Locale(identifier: "en_US_POSIX")
        dayFormatter.timeZone = .current
        dayFormatter.dateFormat = "yyyy-MM-dd"
        let timeFormatter = DateFormatter()
        timeFormatter.locale = Locale(identifier: "en_US_POSIX")
        timeFormatter.timeZone = .current
        timeFormatter.dateFormat = "HH:mm"
        return DAYLINEInterchange(
            schemaVersion: 1,
            appVersion: "0.2.0",
            createdAt: ISO8601DateFormatter().string(from: Date()),
            timezone: TimeZone.current.identifier,
            locale: Locale.current.identifier,
            tasks: tasks.map { task in
                DAYLINEPortableTask(
                    id: task.id.uuidString,
                    title: task.title,
                    day: dayFormatter.string(from: task.createdAt),
                    done: task.isDone,
                    detail: task.detail.isEmpty ? nil : task.detail
                )
            },
            events: agenda.map { item in
                DAYLINEPortableEvent(
                    id: item.id.uuidString,
                    day: dayFormatter.string(from: item.startAt),
                    start: timeFormatter.string(from: item.startAt),
                    title: item.title,
                    duration: 60,
                    note: item.note.isEmpty ? nil : item.note
                )
            },
            sessions: focusRecords.map { record in
                DAYLINEPortableSession(
                    id: record.id.uuidString,
                    title: "集中時間",
                    start: record.startedAt.timeIntervalSince1970 * 1000,
                    minutes: max(1, Int((record.duration / 60).rounded()))
                )
            },
            notes: [],
            alarms: [],
            theme: "folio",
            privacy: false
        )
    }

    private func importSharedData(_ shared: DAYLINEInterchange) -> ([DAYLINETask], [DAYLINEAgendaItem], [DAYLINEFocusRecord]) {
        let dayFormatter = DateFormatter()
        dayFormatter.locale = Locale(identifier: "en_US_POSIX")
        dayFormatter.timeZone = .current
        dayFormatter.dateFormat = "yyyy-MM-dd"
        let eventFormatter = DateFormatter()
        eventFormatter.locale = Locale(identifier: "en_US_POSIX")
        eventFormatter.timeZone = .current
        eventFormatter.dateFormat = "yyyy-MM-dd HH:mm"

        let importedTasks = shared.tasks.map { item in
            DAYLINETask(
                id: UUID(uuidString: item.id) ?? UUID(),
                title: item.title,
                detail: item.detail ?? "",
                dueDate: nil,
                isDone: item.done,
                createdAt: dayFormatter.date(from: item.day) ?? Date()
            )
        }
        let importedAgenda = shared.events.compactMap { item -> DAYLINEAgendaItem? in
            guard let date = eventFormatter.date(from: "\(item.day) \(item.start)") else { return nil }
            return DAYLINEAgendaItem(
                id: UUID(uuidString: item.id) ?? UUID(),
                title: item.title,
                startAt: date,
                note: item.note ?? ""
            )
        }
        let importedSessions = shared.sessions.map { item in
            DAYLINEFocusRecord(
                id: UUID(uuidString: item.id) ?? UUID(),
                startedAt: Date(timeIntervalSince1970: item.start / 1000),
                duration: TimeInterval(max(1, item.minutes) * 60)
            )
        }
        return (importedTasks, importedAgenda, importedSessions)
    }

    private func persist() {
        guard !fileURL.path.isEmpty else { return }
        do {
            let data = try JSONEncoder.pretty.encode(makeBackup())
            try data.write(to: fileURL, options: .atomic)
        } catch {
            NSLog("DAYLINE local save failed: %@", error.localizedDescription)
        }
    }

    private func showFileError(_ title: String, error: Error?) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = error?.localizedDescription ?? "ファイルの形式を確認してください。"
        alert.alertStyle = .warning
        alert.runModal()
    }
}

private extension JSONEncoder {
    static var pretty: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
}

struct WorkspaceTasksView: View {
    @EnvironmentObject private var store: DAYLINEStore
    @State private var title = ""
    @State private var detail = ""
    @State private var showCompleted = true

    private var visibleTasks: [DAYLINETask] {
        store.tasks.filter { showCompleted || !$0.isDone }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header("TASKS", subtitle: "今日やることを、ここに集約。")
            HStack {
                TextField("新しいタスクを入力", text: $title)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(add)
                Button(action: add) {
                    Label("追加", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            TextField("メモ（任意）", text: $detail)
                .textFieldStyle(.roundedBorder)
            Toggle("完了したタスクも表示", isOn: $showCompleted)
                .toggleStyle(.switch)
                .font(.caption)
                .foregroundStyle(.secondary)
            if visibleTasks.isEmpty {
                VStack(spacing: 8) { Image(systemName: "checkmark.circle").font(.largeTitle).foregroundStyle(.secondary); Text("タスクはありません").font(.headline); Text("上の入力欄からタスクを追加できます。").font(.caption).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(visibleTasks) { task in
                        HStack(spacing: 12) {
                            Button { store.toggleTask(task) } label: {
                                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(task.isDone ? .mint : .secondary)
                            }
                            .buttonStyle(.plain)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(task.title)
                                    .strikethrough(task.isDone)
                                    .foregroundStyle(task.isDone ? .secondary : .primary)
                                if !task.detail.isEmpty {
                                    Text(task.detail).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Button(role: .destructive) { store.deleteTask(task) } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            Spacer(minLength: 0)
        }
        .padding(28)
    }

    private func add() {
        store.addTask(title, detail: detail)
        title = ""
        detail = ""
    }
}

struct WorkspaceAgendaView: View {
    @EnvironmentObject private var store: DAYLINEStore
    @State private var title = ""
    @State private var date = Date().addingTimeInterval(3600)
    @State private var note = ""

    private var upcoming: [DAYLINEAgendaItem] {
        store.agenda.sorted { $0.startAt < $1.startAt }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header("SCHEDULE", subtitle: "予定をローカルに保存。")
            HStack {
                TextField("予定の名前", text: $title)
                    .textFieldStyle(.roundedBorder)
                DatePicker("日時", selection: $date)
                    .labelsHidden()
                Button(action: add) {
                    Label("予定を追加", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            TextField("メモ（任意）", text: $note)
                .textFieldStyle(.roundedBorder)
            if upcoming.isEmpty {
                VStack(spacing: 8) { Image(systemName: "calendar").font(.largeTitle).foregroundStyle(.secondary); Text("予定はまだありません").font(.headline); Text("予定を追加すると、ここに時系列で表示されます。").font(.caption).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(upcoming) { item in
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.startAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.mint)
                                Text(item.title).font(.headline)
                                if !item.note.isEmpty {
                                    Text(item.note).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Button(role: .destructive) { store.deleteAgenda(item) } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            Spacer(minLength: 0)
        }
        .padding(28)
    }

    private func add() {
        store.addAgenda(title, date: date, note: note)
        title = ""
        note = ""
        date = Date().addingTimeInterval(3600)
    }
}

struct WorkspaceFocusView: View {
    @EnvironmentObject private var store: DAYLINEStore
    @State private var selectedMinutes = 25
    @State private var remaining: TimeInterval = 1500
    @State private var endDate: Date?
    @State private var sessionStartedAt: Date?
    @State private var elapsedBeforePause: TimeInterval = 0
    @State private var isRunning = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.2)) { context in
            let value = isRunning ? max(0, (endDate ?? context.date).timeIntervalSince(context.date)) : remaining
            VStack(spacing: 24) {
                header("FOCUS", subtitle: "集中する時間を、静かに積み重ねる。")
                Text(timerText(value))
                    .font(.system(size: 82, weight: .ultraLight, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                if sessionStartedAt == nil {
                    Picker("集中時間", selection: $selectedMinutes) {
                        ForEach([15, 25, 45, 60, 90], id: \.self) { minute in
                            Text("\(minute) 分").tag(minute)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 360)
                    .onChange(of: selectedMinutes) { _ in remaining = TimeInterval(selectedMinutes * 60) }
                }
                HStack(spacing: 12) {
                    Button(isRunning ? "一時停止" : "集中開始") {
                        if isRunning {
                            remaining = max(0, (endDate ?? .now).timeIntervalSinceNow)
                            elapsedBeforePause += max(0, TimeInterval(selectedMinutes * 60) - remaining - elapsedBeforePause)
                            endDate = nil
                            isRunning = false
                        } else if remaining > 0 {
                            if sessionStartedAt == nil { sessionStartedAt = Date() }
                            endDate = Date().addingTimeInterval(remaining)
                            isRunning = true
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!isRunning && remaining <= 0)
                    Button("終了・記録") {
                        finishSession(remaining: value)
                    }
                    .buttonStyle(.bordered)
                    .disabled(sessionStartedAt == nil)
                    Button("リセット") {
                        isRunning = false
                        endDate = nil
                        sessionStartedAt = nil
                        elapsedBeforePause = 0
                        remaining = TimeInterval(selectedMinutes * 60)
                    }
                    .buttonStyle(.bordered)
                }
                HStack(spacing: 24) {
                    metric("累計セッション", value: "\(store.focusRecords.count)")
                    metric("累計集中時間", value: totalFocus)
                }
                if !store.focusRecords.isEmpty {
                    List(store.focusRecords.prefix(5)) { record in
                        HStack {
                            Text(record.startedAt.formatted(date: .abbreviated, time: .shortened))
                            Spacer()
                            Text(durationText(record.duration)).monospacedDigit()
                        }
                    }
                    .frame(maxWidth: 430, maxHeight: 160)
                    .scrollContentBackground(.hidden)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(30)
        }
        .onAppear { remaining = TimeInterval(selectedMinutes * 60) }
    }

    private var totalFocus: String {
        let minutes = Int(store.focusRecords.reduce(0) { $0 + $1.duration } / 60)
        return "\(minutes / 60)時間\(minutes % 60)分"
    }

    private func finishSession(remaining value: TimeInterval) {
        guard let start = sessionStartedAt else { return }
        let activeSegment = isRunning ? max(0, TimeInterval(selectedMinutes * 60) - elapsedBeforePause - max(0, value)) : 0
        let duration = elapsedBeforePause + activeSegment
        store.addFocusRecord(startedAt: start, duration: duration)
        isRunning = false
        endDate = nil
        sessionStartedAt = nil
        elapsedBeforePause = 0
        remaining = TimeInterval(selectedMinutes * 60)
    }

    private func timerText(_ value: TimeInterval) -> String {
        let seconds = max(0, Int(value.rounded(.up)))
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private func durationText(_ value: TimeInterval) -> String {
        let minutes = Int(value / 60)
        return "\(minutes)分"
    }
}

struct WorkspaceDataView: View {
    @EnvironmentObject private var store: DAYLINEStore

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header("DATA & BACKUP", subtitle: "データはこのMac内に保存。必要なときだけファイルに出し入れ。")
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Label("ローカル保存", systemImage: "internaldrive")
                        .font(.headline)
                    Text("タスク・予定・集中記録は、このMacのアプリケーションサポート領域にJSON形式で保存されます。クラウド送信やアカウント登録は行いません。")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    HStack {
                        Label("\(store.tasks.count) タスク", systemImage: "checklist")
                        Label("\(store.agenda.count) 予定", systemImage: "calendar")
                        Label("\(store.focusRecords.count) 集中記録", systemImage: "timer")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(8)
            }
            HStack(spacing: 12) {
                Button { store.exportBackup() } label: {
                    Label("JSONを書き出す", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.borderedProminent)
                Button { store.importBackup() } label: {
                    Label("バックアップを読み込む", systemImage: "square.and.arrow.down")
                }
                .buttonStyle(.bordered)
            }
            Text("読み込み時は現在のデータを置き換える前に確認を表示します。大切なデータは定期的に書き出してください。")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(28)
    }
}

@ViewBuilder
private func metric(_ title: String, value: String) -> some View {
    VStack(spacing: 4) {
        Text(value).font(.title3.weight(.semibold)).monospacedDigit()
        Text(title).font(.caption).foregroundStyle(.secondary)
    }
}

@ViewBuilder
private func header(_ title: String, subtitle: String) -> some View {
    VStack(alignment: .leading, spacing: 6) {
        Text(title)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .tracking(4)
            .foregroundStyle(.mint)
        Text(subtitle)
            .font(.title3.weight(.medium))
    }
}
