import SwiftUI
import WidgetKit

struct YardCastWidget: Widget {
    let kind: String = "YardCastWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: YardCastWidgetProvider()) { _ in
            YardCastWidgetView()
        }
        .configurationDisplayName("YardCast")
        .description("Tempest conditions at a glance (stub).")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct YardCastWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> YardCastWidgetEntry {
        YardCastWidgetEntry(date: .now, summary: "—")
    }

    func getSnapshot(in context: Context, completion: @escaping (YardCastWidgetEntry) -> Void) {
        completion(YardCastWidgetEntry(date: .now, summary: "Stub"))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<YardCastWidgetEntry>) -> Void) {
        let entry = YardCastWidgetEntry(date: .now, summary: "Stub")
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(900))))
    }
}

struct YardCastWidgetEntry: TimelineEntry {
    let date: Date
    let summary: String
}

struct YardCastWidgetView: View {
    var entry: YardCastWidgetProvider.Entry = YardCastWidgetEntry(date: .now, summary: "Stub")

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("YardCast")
                .font(.headline)
            Text(entry.summary)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}