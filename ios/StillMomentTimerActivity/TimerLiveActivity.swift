//
//  TimerLiveActivity.swift
//  Still Moment
//
//  Live Activity of the silent meditation (ios-074): the card on the Lock Screen and the
//  views iOS requires for the Dynamic Island.
//

import ActivityKit
import SwiftUI
import WidgetKit

@main
struct StillMomentTimerActivityBundle: WidgetBundle {
    var body: some Widget {
        TimerLiveActivity()
    }
}

struct TimerLiveActivity: Widget {
    /// Standard margin of a Live Activity (Human Interface Guidelines)
    private static let cardMargin: CGFloat = 14

    /// Room for the minutes in the compact Dynamic Island: fits "61 Minuten", wider hides status icons
    private static let compactMinutesWidth: CGFloat = 54

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerActivityAttributes.self) { context in
            CardText(context: context)
                .padding(Self.cardMargin)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    CardText(context: context)
                }
            } compactLeading: {
                MeditationSymbol()
            } compactTrailing: {
                RemainingTime(context: context)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: Self.compactMinutesWidth)
            } minimal: {
                MeditationSymbol()
            }
        }
    }
}

/// Title and remaining time, one line each.
private struct CardText: View {
    let context: ActivityViewContext<TimerActivityAttributes>

    var body: some View {
        VStack(spacing: 4) {
            Text("lockScreenCard.title")
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            RemainingTime(context: self.context)
                .font(.title2)
        }
        .frame(maxWidth: .infinity)
    }
}

/// The remaining whole minutes, or "finished".
///
/// The system counts the minutes and switches over at the stale date (the end of the meditation),
/// both without the app.
private struct RemainingTime: View {
    let context: ActivityViewContext<TimerActivityAttributes>

    var body: some View {
        Group {
            if self.context.state.isFinished || self.context.isStale {
                Text("lockScreenCard.finished")
            } else {
                // `.currentDate` keeps counting in a Live Activity, `.now` would stand still
                Text(
                    .currentDate,
                    format: .timer(
                        countingDownIn: self.context.attributes.startDate..<self.context.attributes.countdownEnd,
                        showsHours: false,
                        maxPrecision: .seconds(60)
                    )
                )
            }
        }
        .lineLimit(1)
        .multilineTextAlignment(.center)
    }
}

/// Stands for the title where the Dynamic Island has no room for text.
private struct MeditationSymbol: View {
    var body: some View {
        Image(systemName: "timer")
            .accessibilityLabel(Text("lockScreenCard.title"))
    }
}
