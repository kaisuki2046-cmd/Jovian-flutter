import AppIntents
import SwiftUI
import UIKit
import WidgetKit

private struct NoteEntry: TimelineEntry {
    let date: Date
    let topic: Int
    static let names = ["出行建议", "幸运色", "财运", "桃花运"]
    static let offsetKey = "dailyNoteOffset"

    static func offset(at date: Date) -> Int {
        let defaults = UserDefaults.standard
        if let offset = defaults.object(forKey: offsetKey) as? Int { return offset }
        let offset = (24 - Calendar.current.component(.hour, from: date)) % names.count
        defaults.set(offset, forKey: offsetKey)
        return offset
    }

    var artwork: UIImage? {
        let local = date.timeIntervalSince1970 + Double(TimeZone.current.secondsFromGMT(for: date))
        let phase = Int(floor(local / 86400)) % 8
        guard let path = Bundle.main.path(forResource: "note_\(topic)_\(phase)",
                                           ofType: "png", inDirectory: "notes") else { return nil }
        return UIImage(contentsOfFile: path)
    }

    var caption: String {
        let format = DateFormatter()
        format.locale = Locale(identifier: "zh_CN")
        format.dateFormat = "M月d日  EEEE"
        return format.string(from: date)
    }
}

private struct NoteProvider: TimelineProvider {
    func placeholder(in context: Context) -> NoteEntry {
        NoteEntry(date: Date(), topic: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (NoteEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NoteEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .hour, for: now)?.start ?? now
        let offset = NoteEntry.offset(at: now)
        let entries = (0..<24).map { hours -> NoteEntry in
            let date = hours == 0 ? now : start.addingTimeInterval(Double(hours * 3600))
            let index = (calendar.component(.hour, from: date) + offset) % NoteEntry.names.count
            return NoteEntry(date: date, topic: index)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

@available(iOS 17.0, *)
struct NextDailyNote: AppIntent {
    static var title: LocalizedStringResource = "换一张便签"
    static var isDiscoverable: Bool { false }

    func perform() async throws -> some IntentResult {
        let next = (NoteEntry.offset(at: Date()) + 1) % NoteEntry.names.count
        UserDefaults.standard.set(next, forKey: NoteEntry.offsetKey)
        return .result()
    }
}

private struct NoteFace: View {
    @Environment(\.widgetFamily) private var family
    let entry: NoteEntry
    private let inks = [0x28624b, 0x5b4d65, 0x44556a, 0x8b405b]

    private var ink: Color {
        let hex = inks[entry.topic]
        return Color(red: Double(hex >> 16) / 255, green: Double((hex >> 8) & 255) / 255,
                     blue: Double(hex & 255) / 255, opacity: 0.84)
    }

    var body: some View {
        GeometryReader { geometry in
            // Allow for the home screen's fixed grid and WidgetKit's own margins.
            let availableHeight = geometry.size.height * (family == .systemLarge ? 0.9 : 1)
            let scale = min(geometry.size.width / 360, availableHeight / 424)
            ZStack {
                if let image = entry.artwork {
                    Image(uiImage: image).resizable().scaledToFit()
                } else {
                    Text(NoteEntry.names[entry.topic])
                }
                Text(entry.caption)
                    .font(.system(size: 14 * scale, weight: .semibold))
                    .foregroundColor(ink)
                    .position(x: 180 * scale, y: 80.6 * scale)
            }
            .frame(width: 360 * scale, height: 424 * scale)
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(NoteEntry.names[entry.topic])，\(entry.caption)"))
    }
}

@main
struct DailyNoteWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "JovianDailyNote", provider: NoteProvider()) { entry in
            if #available(iOS 17.0, *) {
                Button(intent: NextDailyNote()) { NoteFace(entry: entry) }
                    .buttonStyle(.plain)
                    .accessibilityHint("轻点换一张")
                    .containerBackground(for: .widget) { Color(uiColor: .secondarySystemBackground) }
            } else {
                NoteFace(entry: entry)
            }
        }
        .configurationDisplayName("每日便签")
        .description("出行建议、幸运色、财运和桃花运，每小时轮换。")
        .supportedFamilies([.systemSmall, .systemLarge])
    }
}
