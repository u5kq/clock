import SwiftUI
import AppKit

@main
struct DAYLINEScreenApp: App {
    var body: some Scene {
        WindowGroup {
            ClockView()
                .frame(minWidth: 720, minHeight: 440)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {}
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
    @State private var isFullScreen = false

    private var foreground: Color { Color(hex: foregroundHex) }
    private var background: Color { Color(hex: backgroundHex) }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            background.ignoresSafeArea()
            VStack(spacing: 20) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let now = context.date
                    VStack(alignment: horizontalAlignment, spacing: 18) {
                        Text(formatTime(now))
                            .font(.system(size: fontSize, weight: .ultraLight, design: .rounded))
                            .monospacedDigit()
                            .tracking(-3)
                            .foregroundStyle(foreground)
                            .minimumScaleFactor(0.4)
                            .lineLimit(1)
                        if showDate {
                            Text(now.formatted(.dateTime.weekday(.wide).month(.wide).day().year()).uppercased())
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .tracking(3)
                                .foregroundStyle(foreground.opacity(0.62))
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: frameAlignment)
                }
            }
            .padding(50)

            HStack(spacing: 10) {
                Button { showingSettings = true } label: {
                    Image(systemName: "slider.horizontal.3").padding(10)
                }
                .help("表示設定")
                Button {
                    NSApp.keyWindow?.toggleFullScreen(nil)
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right").padding(10)
                }
                .help("フルスクリーン")
            }
            .buttonStyle(.plain)
            .foregroundStyle(foreground.opacity(0.8))
            .padding(18)
        }
        .sheet(isPresented: $showingSettings) { SettingsView() }
        .background(background)
    }

    private func formatTime(_ date: Date) -> String {\n        let formatter = DateFormatter()\n        formatter.locale = Locale(identifier: "en_US_POSIX")\n        formatter.dateFormat = hour24 ? (seconds ? "HH:mm:ss" : "HH:mm") : (seconds ? "h:mm:ss a" : "h:mm a")\n        return formatter.string(from: date)\n    }\n\n    private var horizontalAlignment: HorizontalAlignment {
        alignment == "left" ? .leading : alignment == "right" ? .trailing : .center
    }
    private var frameAlignment: Alignment {
        alignment == "left" ? .leading : alignment == "right" ? .trailing : .center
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
                Slider(value: $fontSize, in: 56...240, step: 2) {
                    Text("文字サイズ")
                }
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
        guard let components = NSColor(self).usingColorSpace(.deviceRGB)?.cgColor.components else { return "EEF1EB" }
        let r = Int((components[0] * 255).rounded())
        let g = Int((components[1] * 255).rounded())
        let b = Int((components[2] * 255).rounded())
        return String(format: "%02X%02X%02X", r, g, b)
    }
}
