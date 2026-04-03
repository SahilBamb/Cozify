import WidgetKit
import SwiftUI

// MARK: - Cozy Tips Data

struct CozyTip {
    let icon: String
    let title: String
    let description: String
}

private let cozyTips: [CozyTip] = [
    CozyTip(icon: "flame.fill", title: "Light a Candle", description: "A flickering candle adds instant warmth to any room."),
    CozyTip(icon: "leaf.fill", title: "Add Greenery", description: "A potted plant brings life and freshness to your space."),
    CozyTip(icon: "bed.double.fill", title: "Layer Textiles", description: "Drape a chunky knit throw over your sofa for texture."),
    CozyTip(icon: "lamp.desk.fill", title: "Warm Lighting", description: "Swap overhead lights for a warm-toned table lamp."),
    CozyTip(icon: "cup.and.saucer.fill", title: "Cozy Corner", description: "Create a reading nook with a cushion and a warm drink."),
    CozyTip(icon: "music.note", title: "Ambient Sounds", description: "Soft jazz or rain sounds make a room feel like a retreat."),
    CozyTip(icon: "book.fill", title: "Stack Some Books", description: "A curated stack of books adds warmth and personality."),
    CozyTip(icon: "paintbrush.fill", title: "Warm Tones", description: "Add amber, terracotta, or honey-toned accents."),
    CozyTip(icon: "sparkles", title: "Fairy Lights", description: "String lights create a magical, inviting atmosphere."),
    CozyTip(icon: "cloud.fill", title: "Plush Rug", description: "A soft rug underfoot transforms a room's comfort level."),
    CozyTip(icon: "photo.artframe", title: "Personal Art", description: "Hang art that tells a story and makes you smile."),
    CozyTip(icon: "house.fill", title: "Declutter", description: "A tidy space feels calmer and more inviting."),
]

// MARK: - Timeline Entry

struct CozyTipEntry: TimelineEntry {
    let date: Date
    let tip: CozyTip
}

// MARK: - Timeline Provider

struct CozyTipProvider: TimelineProvider {
    func placeholder(in context: Context) -> CozyTipEntry {
        CozyTipEntry(date: Date(), tip: cozyTips[0])
    }

    func getSnapshot(in context: Context, completion: @escaping (CozyTipEntry) -> Void) {
        let entry = CozyTipEntry(date: Date(), tip: tipForToday())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CozyTipEntry>) -> Void) {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!

        let entry = CozyTipEntry(date: today, tip: tipForToday())
        let timeline = Timeline(entries: [entry], policy: .after(tomorrow))
        completion(timeline)
    }

    private func tipForToday() -> CozyTip {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return cozyTips[dayOfYear % cozyTips.count]
    }
}

// MARK: - Widget Colors (mirroring CozyTheme without app target dependency)

private enum WidgetColors {
    static let candlelitCream = Color(red: 1.0, green: 0.973, blue: 0.937)
    static let warmParchment = Color(red: 1.0, green: 0.945, blue: 0.875)
    static let amberHearth = Color(red: 0.835, green: 0.604, blue: 0.294)
    static let burntAmber = Color(red: 0.722, green: 0.478, blue: 0.239)
    static let honeyGold = Color(red: 0.941, green: 0.812, blue: 0.604)
    static let espresso = Color(red: 0.165, green: 0.110, blue: 0.071)
    static let walnutBrown = Color(red: 0.545, green: 0.357, blue: 0.180)

    static let backgroundGradient = LinearGradient(
        colors: [candlelitCream, warmParchment],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let amberGradient = LinearGradient(
        colors: [amberHearth, burntAmber],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Small Widget View

struct SmallWidgetView: View {
    let entry: CozyTipEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: entry.tip.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(WidgetColors.amberGradient)

                Text("Daily Cozy Tip")
                    .font(.custom("Georgia-Bold", size: 12))
                    .foregroundColor(WidgetColors.walnutBrown)
            }

            Spacer()

            Text(entry.tip.title)
                .font(.custom("Georgia-Bold", size: 16))
                .foregroundColor(WidgetColors.espresso)
                .lineLimit(2)

            Text(entry.tip.description)
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundColor(WidgetColors.walnutBrown)
                .lineLimit(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WidgetColors.backgroundGradient)
    }
}

// MARK: - Medium Widget View

struct MediumWidgetView: View {
    let entry: CozyTipEntry

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(WidgetColors.honeyGold.opacity(0.3))
                    .frame(width: 56, height: 56)

                Image(systemName: entry.tip.icon)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(WidgetColors.amberGradient)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Daily Cozy Tip")
                    .font(.custom("Georgia", size: 12))
                    .foregroundColor(WidgetColors.walnutBrown)
                    .textCase(.uppercase)
                    .tracking(0.5)

                Text(entry.tip.title)
                    .font(.custom("Georgia-Bold", size: 20))
                    .foregroundColor(WidgetColors.espresso)
                    .lineLimit(1)

                Text(entry.tip.description)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(WidgetColors.walnutBrown)
                    .lineLimit(2)
            }

            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(WidgetColors.backgroundGradient)
    }
}

// MARK: - Lock Screen Widget View

struct LockScreenWidgetView: View {
    let entry: CozyTipEntry

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: entry.tip.icon)
                .font(.system(size: 18, weight: .semibold))

            Text(entry.tip.title)
                .font(.custom("Georgia-Bold", size: 11))
                .lineLimit(1)
        }
    }
}

// MARK: - Main Widget

struct CozifyDailyTipWidget: Widget {
    let kind: String = "CozifyDailyTip"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CozyTipProvider()) { entry in
            if #available(iOS 17.0, *) {
                CozifyWidgetEntryView(entry: entry)
                    .containerBackground(for: .widget) {
                        WidgetColors.backgroundGradient
                    }
            } else {
                CozifyWidgetEntryView(entry: entry)
            }
        }
        .configurationDisplayName("Daily Cozy Tip")
        .description("Get a daily suggestion to make your space cozier.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
    }
}

struct CozifyWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: CozyTipEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .accessoryCircular:
            LockScreenWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Widget Bundle

@main
struct CozifyWidgetBundle: WidgetBundle {
    var body: some Widget {
        CozifyDailyTipWidget()
    }
}

// MARK: - Previews

#Preview("Small", as: .systemSmall) {
    CozifyDailyTipWidget()
} timeline: {
    CozyTipEntry(date: Date(), tip: cozyTips[0])
    CozyTipEntry(date: Date(), tip: cozyTips[3])
}

#Preview("Medium", as: .systemMedium) {
    CozifyDailyTipWidget()
} timeline: {
    CozyTipEntry(date: Date(), tip: cozyTips[1])
}
