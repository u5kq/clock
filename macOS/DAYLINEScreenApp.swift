import SwiftUI
import AppKit

@main
struct DAYLINEScreenApp: App {
    var body: some Scene {
        WindowGroup {
            DAYLINEDashboard()
                .frame(minWidth: 760, minHeight: 520)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

private enum DAYLINEPage: String, CaseIterable, Identifiable {
    case clock = "時計"
    case timer = "タイマー"
    case stopwatch = "ストップウォッチ"
    case world = "世界時計"
    case tasks = "タスク"
    case schedule = "予定"
    case focus = "集中"
    case data = "データ管理"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .clock: "clock"
        case .timer: "timer"
        case .stopwatch: "stopwatch"
        case .world: "globe"
        case .tasks: "checklist"
        case .schedule: "calendar"
        case .focus: "scope"
        case .data: "externaldrive"
        }
    }
}

struct DAYLINEDashboard: View {
    @State private var selection: DAYLINEPage? = .clock
    @StateObject private var store = DAYLINEStore()

    var body: some View {
        NavigationSplitView {
            List(DAYLINEPage.allCases, selection: $selection) { page in
                Label(page.rawValue, systemImage: page.symbol)
                    .tag(page as DAYLINEPage?)
            }
            .listStyle(.sidebar)
            .navigationTitle("DAYLINE")
            .frame(minWidth: 190)
        } detail: {
            Group {
                switch selection ?? .clock {
                case .clock: ClockView()
                case .timer: TimerView()
                case .stopwatch: StopwatchView()
                case .world: WorldClockView()
                case .tasks: WorkspaceTasksView()
                case .schedule: WorkspaceAgendaView()
                case .focus: WorkspaceFocusView()
                case .data: WorkspaceDataView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: "090B0A"))
        }
        .environmentObject(store)
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Text("DAYLINE")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct ClockView: View {
    @AppStorage("dayline.hour24") private var hour24 = true
    @AppStorage("dayline.seconds") private var seconds = false
    @AppStorage("dayline.showDate") private var showDate = true
    @AppStorage("dayline.fontSize") private var fontSize = 148.0
    @AppStorage("dayline.foreground") private var foregroundHex = "EEF1EB"
    @AppStorage("dayline.background") private var backgroundHex = "090B0A"
    @AppStorage("dayline.alignment") private var alignment = "center"
    @State private var showingSettings = false

    private var foreground: Color { Color(hex: foregroundHex) }
    private var background: Color { Color(hex: backgroundHex) }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            background.ignoresSafeArea()
            TimelineView(.periodic(from: .now, by: 1)) { context in
                VStack(alignment: horizontalAlignment, spacing: 18) {
                    Text(formatTime(context.date))
                        .font(.system(size: fontSize, weight: .ultraLight, design: .rounded))
                        .monospacedDigit()
                        .tracking(-3)
                        .foregroundStyle(foreground)
                        .minimumScaleFactor(0.4)
                        .lineLimit(1)
                    if showDate {
                        Text(context.date.formatted(.dateTime.weekday(.wide).month(.wide).day().year()).uppercased())
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .tracking(3)
                            .foregroundStyle(foreground.opacity(0.62))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: frameAlignment)
                .padding(50)
            }
            Button { showingSettings = true } label: {
                Image(systemName: "slider.horizontal.3").padding(12)
            }
            .buttonStyle(.plain)
            .foregroundStyle(foreground.opacity(0.8))
            .help("表示設定")
            .padding(16)
        }
        .sheet(isPresented: $showingSettings) { SettingsView() }
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = hour24 ? (seconds ? "HH:mm:ss" : "HH:mm") : (seconds ? "h:mm:ss a" : "h:mm a")
        return formatter.string(from: date)
    }

    private var horizontalAlignment: HorizontalAlignment {
        alignment == "left" ? .leading : alignment == "right" ? .trailing : .center
    }
    private var frameAlignment: Alignment {
        alignment == "left" ? .leading : alignment == "right" ? .trailing : .center
    }
}

struct TimerView: View {
    @State private var minutes = 5
    @State private var seconds = 0
    @State private var remaining: TimeInterval = 300
    @State private var endDate: Date?
    @State private var isRunning = false

    private var configuredDuration: TimeInterval { TimeInterval(minutes * 60 + seconds) }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.2)) { context in
            let value = isRunning ? max(0, (endDate ?? context.date).timeIntervalSince(context.date)) : remaining
            VStack(spacing: 28) {
                Text("TIMER")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(4)
                    .foregroundStyle(.secondary)
                Text(clockString(value))
                    .font(.system(size: 88, weight: .ultraLight, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                if !isRunning {
                    HStack(spacing: 18) {
                        Picker("分", selection: $minutes) {
                            ForEach(0..<100, id: \.self) { Text("\($0) 分").tag($0) }
                        }
                        .frame(width: 120)
                        Picker("秒", selection: $seconds) {
                            ForEach(0..<60, id: \.self) { Text("\($0) 秒").tag($0) }
                        }
                        .frame(width: 120)
                    }
                    .onChange(of: minutes) { _ in remaining = configuredDuration }
                    .onChange(of: seconds) { _ in remaining = configuredDuration }
                }
                HStack(spacing: 12) {
                    Button(isRunning ? "一時停止" : "スタート") {
                        if isRunning {
                            remaining = max(0, (endDate ?? .now).timeIntervalSinceNow)
                            endDate = nil
                            isRunning = false
                        } else if remaining > 0 {
                            endDate = Date().addingTimeInterval(remaining)
                            isRunning = true
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!isRunning && remaining <= 0)
                    Button("リセット") {
                        isRunning = false
                        endDate = nil
                        remaining = configuredDuration
                    }
                    .buttonStyle(.bordered)
                }
                if isRunning && value <= 0 {
                    Text("時間になりました")
                        .font(.headline)
                        .foregroundStyle(.mint)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(36)
        }
        .onAppear { remaining = configuredDuration }
    }

    private func clockString(_ value: TimeInterval) -> String {
        let total = max(0, Int(value.rounded(.up)))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

struct StopwatchView: View {
    @State private var accumulated: TimeInterval = 0
    @State private var startedAt: Date?
    @State private var laps: [TimeInterval] = []

    private var isRunning: Bool { startedAt != nil }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.05)) { context in
            let elapsed = accumulated + (startedAt.map { context.date.timeIntervalSince($0) } ?? 0)
            VStack(spacing: 24) {
                Text("STOPWATCH")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(4)
                    .foregroundStyle(.secondary)
                Text(stopwatchString(elapsed))
                    .font(.system(size: 76, weight: .ultraLight, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                HStack(spacing: 12) {
                    Button(isRunning ? "停止" : "スタート") {
                        if let start = startedAt {
                            accumulated += Date().timeIntervalSince(start)
                            startedAt = nil
                        } else {
                            startedAt = Date()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    Button("ラップ") {
                        guard isRunning else { return }
                        laps.insert(elapsed, at: 0)
                    }
                    .buttonStyle(.bordered)
                    .disabled(!isRunning)
                    Button("リセット") {
                        startedAt = nil
                        accumulated = 0
                        laps.removeAll()
                    }
                    .buttonStyle(.bordered)
                    .disabled(isRunning || (accumulated == 0 && laps.isEmpty))
                }
                if !laps.isEmpty {
                    List {
                        ForEach(laps.indices, id: \.self) { index in
                            HStack {
                                Text("ラップ \\(laps.count - index)")
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(stopwatchString(laps[index])).monospacedDigit()
                            }
                        }
                    }
                    .frame(maxWidth: 420, maxHeight: 220)
                    .scrollContentBackground(.hidden)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(32)
        }
    }

    private func stopwatchString(_ value: TimeInterval) -> String {
        let centiseconds = max(0, Int(value * 100))
        let minutes = centiseconds / 6000
        let seconds = (centiseconds / 100) % 60
        let fraction = centiseconds % 100
        return String(format: "%02d:%02d.%02d", minutes, seconds, fraction)
    }
}

struct WorldClockView: View {
    private let cities: [(String, String)] = [
        ("東京", "Asia/Tokyo"),
        ("ロンドン", "Europe/London"),
        ("ニューヨーク", "America/New_York"),
        ("ロサンゼルス", "America/Los_Angeles"),
        ("シンガポール", "Asia/Singapore"),
        ("シドニー", "Australia/Sydney")
    ]

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(alignment: .leading, spacing: 18) {
                Text("WORLD CLOCK")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(4)
                    .foregroundStyle(.secondary)
                ForEach(cities.indices, id: \.self) { index in
                    let city = cities[index].0
                    let identifier = cities[index].1
                    let zone = TimeZone(identifier: identifier) ?? .current
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(city).font(.headline)
                            Text(zone.abbreviation(for: context.date) ?? identifier)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(context.date.formatted(.dateTime.hour().minute().timeZone(zone)))
                            .font(.system(size: 30, weight: .light, design: .rounded))
                            .monospacedDigit()
                    }
                    Divider().opacity(0.35)
                }
            }
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(36)
        }
    }
}

struct SettingsView: View {
    @AppStorage("dayline.hour24") private var hour24 = true
    @AppStorage("dayline.seconds") private var seconds = false
    @AppStorage("dayline.showDate") private var showDate = true
    @AppStorage("dayline.fontSize") private var fontSize = 148.0
    @AppStorage("dayline.foreground") private var foregroundHex = "EEF1EB"
    @AppStorage("dayline.background") private var backgroundHex = "090B0A"
    @AppStorage("dayline.alignment") private var alignment = "center"

    var body: some View {
        Form {
            Section("時刻表示") {
                Toggle("24時間表示", isOn: $hour24)
                Toggle("秒を表示", isOn: $seconds)
                Toggle("日付を表示", isOn: $showDate)
                Picker("配置", selection: $alignment) {
                    Text("中央").tag("center")
                    Text("左寄せ").tag("left")
                    Text("右寄せ").tag("right")
                }
                Slider(value: $fontSize, in: 56...240, step: 2) { Text("文字サイズ") }
                Text("\(Int(fontSize)) pt").foregroundStyle(.secondary)
            }
            Section("カラー") {
                ColorPicker("文字色", selection: Binding(
                    get: { Color(hex: foregroundHex) },
                    set: { foregroundHex = $0.hexString }
                ))
                ColorPicker("背景色", selection: Binding(
                    get: { Color(hex: backgroundHex) },
                    set: { backgroundHex = $0.hexString }
                ))
            }
        }
        .formStyle(.grouped)
        .frame(width: 360, height: 390)
        .padding(.top, 8)
    }
}

extension Color {
    init(hex: String) {
        let value = UInt64(hex, radix: 16) ?? 0
        self.init(.sRGB,
                  red: Double((value >> 16) & 0xff) / 255,
                  green: Double((value >> 8) & 0xff) / 255,
                  blue: Double(value & 0xff) / 255,
                  opacity: 1)
    }

    var hexString: String {
        guard let components = NSColor(self).usingColorSpace(.deviceRGB)?.cgColor.components,
              components.count >= 3 else { return "EEF1EB" }
        let r = Int((components[0] * 255).rounded())
        let g = Int((components[1] * 255).rounded())
        let b = Int((components[2] * 255).rounded())
        return String(format: "%02X%02X%02X", r, g, b)
    }
}
