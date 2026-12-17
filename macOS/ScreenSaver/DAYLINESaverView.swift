import AppKit
import ScreenSaver

@objc(DAYLINESaverView)
final class DAYLINESaverView: ScreenSaverView {
    private let defaults = ScreenSaverDefaults(forModuleWithName: "jp.forio.dayline.saver")

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        defaults?.register(defaults: ["dayline.saver.24hour": true, "dayline.saver.showDate": true])
        animationTimeInterval = 1.0
        autoresizingMask = [.width, .height]
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedRed: 9.0/255.0, green: 11.0/255.0, blue: 10.0/255.0, alpha: 1).cgColor
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        defaults?.register(defaults: ["dayline.saver.24hour": true, "dayline.saver.showDate": true])
        animationTimeInterval = 1.0
        wantsLayer = true
    }

    override var hasConfigureSheet: Bool { false }

    override func draw(_ rect: NSRect) {
        super.draw(rect)
        NSColor(calibratedRed: 9.0/255.0, green: 11.0/255.0, blue: 10.0/255.0, alpha: 1).setFill()
        rect.fill()

        let now = Date()
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = (defaults?.bool(forKey: "dayline.saver.24hour") ?? true) ? "HH:mm" : "h:mm a"
        let time = formatter.string(from: now)

        let size = min(min(bounds.width * 0.19, bounds.height * 0.34), 180)
        let font = NSFont.monospacedDigitSystemFont(ofSize: max(48, size), weight: .ultraLight)
        let color = NSColor(calibratedRed: 0.93, green: 0.95, blue: 0.92, alpha: 1)
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color, .kern: -2.0]
        let timeSize = (time as NSString).size(withAttributes: attributes)
        let timePoint = NSPoint(x: bounds.midX - timeSize.width / 2, y: bounds.midY - timeSize.height / 2 + 12)
        (time as NSString).draw(at: timePoint, withAttributes: attributes)

        if (defaults?.bool(forKey: "dayline.saver.showDate") ?? true) {
            let dateFormatter = DateFormatter()
            dateFormatter.locale = Locale(identifier: "en_US")
            dateFormatter.dateFormat = "EEEE, MMMM d"
            let date = dateFormatter.string(from: now).uppercased()
            let dateAttributes: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 12, weight: .medium),
                .foregroundColor: color.withAlphaComponent(0.62),
                .kern: 3.0
            ]
            let dateSize = (date as NSString).size(withAttributes: dateAttributes)
            (date as NSString).draw(at: NSPoint(x: bounds.midX - dateSize.width / 2, y: timePoint.y - 34), withAttributes: dateAttributes)
        }
    }

    override func animateOneFrame() {
        setNeedsDisplay(bounds)
    }
}
