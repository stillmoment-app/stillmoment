//
//  MeditationSourceCard.swift
//  Still Moment
//
//  Presentation Layer - Card listing curated meditation sources (recommendations, shared-137).
//

import SwiftUI

/// Card with the curated sources of one language, separated by thin dividers.
///
/// Each row shows name, label "Good start" (if it has one), offer (if it has its own name),
/// description and address. Tapping a row hands its source to `onTap`.
struct MeditationSourceCard: View {
    // MARK: Internal

    let group: MeditationSourceGroup
    let onTap: (MeditationSource) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(self.group.sources.enumerated()), id: \.element.id) { index, source in
                MeditationSourceRow(
                    source: source,
                    showsGoodStart: self.group.showsGoodStart(for: source),
                    showsTopDivider: index > 0
                ) {
                    self.onTap(source)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(self.theme.cardBackground.opacity(.opacitySecondary))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(self.theme.cardBorder, lineWidth: 0.5)
        )
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme
}

// MARK: - Row

private struct MeditationSourceRow: View {
    // MARK: Internal

    let source: MeditationSource
    let showsGoodStart: Bool
    let showsTopDivider: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: self.onTap) {
            HStack(alignment: .center, spacing: 12) {
                self.texts
                Spacer(minLength: 0)
                if !self.dynamicTypeSize.isAccessibilitySize {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(self.theme.textSecondary)
                        .opacity(.opacitySecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) {
            if self.showsTopDivider {
                Rectangle()
                    .fill(self.theme.cardBorder.opacity(.opacitySecondary))
                    .frame(height: 0.5)
                    .padding(.horizontal, 12)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(self.accessibilityLabel)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("library.recommendations.row.\(self.source.id)")
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme
    @Environment(\.dynamicTypeSize)
    private var dynamicTypeSize

    private var texts: some View {
        VStack(alignment: .leading, spacing: 0) {
            self.nameAndLabel
            if let offer = self.source.offer {
                Text(offer)
                    .textStyle(.caption, color: \.textPrimary)
                    .opacity(.opacityTertiary)
            }
            Text(self.source.description)
                .textStyle(.caption, color: \.textSecondary)
                .padding(.top, 4)
            Text(self.source.host)
                .textStyle(.micro, color: \.interactive)
                .padding(.top, 6)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Label next to the name, below it when the text is too large for one line.
    private var nameAndLabel: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                self.name.lineLimit(1)
                self.goodStartLabel
            }
            VStack(alignment: .leading, spacing: 4) {
                self.name
                self.goodStartLabel
            }
        }
    }

    private var name: some View {
        Text(self.source.name)
            .textStyle(.body, color: \.textPrimary)
    }

    @ViewBuilder private var goodStartLabel: some View {
        if self.showsGoodStart {
            Text("guided_meditations.recommendations.goodStart")
                .textStyle(.micro, color: \.textPrimary)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Capsule().fill(self.theme.accentBubbleBackground))
        }
    }

    /// Name, label, offer, description, address — the order in which the row is shown.
    private var accessibilityLabel: String {
        [
            self.source.name,
            self.showsGoodStart
                ? NSLocalizedString("guided_meditations.recommendations.goodStart", comment: "")
                : nil,
            self.source.offer,
            self.source.description,
            self.source.host
        ]
            .compactMap { $0 }
            .joined(separator: ", ")
    }
}
