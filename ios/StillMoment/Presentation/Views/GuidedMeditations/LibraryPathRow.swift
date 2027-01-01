//
//  LibraryPathRow.swift
//  Still Moment
//
//  Presentation Layer - Row with a symbol, a title and a subtitle: a way on, or a hint
//

import SwiftUI

/// What a row shows, and where it leads. Without an action it is a hint to read, not a button.
struct LibraryPathItem: Identifiable {
    /// Accessibility identifier, unique within a page
    let id: String
    let icon: String
    let titleKey: String
    let subtitleKey: String
    var action: (() -> Void)?
}

extension LibraryPathItem {
    init(path: LibraryPath, id: String, action: @escaping () -> Void) {
        self.init(
            id: id,
            icon: path.icon,
            titleKey: "guided_meditations.path.\(path.rawValue).title",
            subtitleKey: "guided_meditations.path.\(path.rawValue).subtitle",
            action: action
        )
    }
}

private extension LibraryPath {
    var icon: String {
        switch self {
        case .find: "magnifyingglass"
        case .own: "folder"
        case .silent: "timer"
        }
    }
}

// MARK: - Row

/// VoiceOver reads title and subtitle as one element.
struct LibraryPathRow: View {
    // MARK: Internal

    let item: LibraryPathItem

    var body: some View {
        if let action = self.item.action {
            Button(action: action) {
                self.content(showsChevron: true)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(self.accessibilityLabel)
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier(self.item.id)
        } else {
            self.content(showsChevron: false)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(self.accessibilityLabel)
                .accessibilityAddTraits(.isStaticText)
                .accessibilityIdentifier(self.item.id)
        }
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme
    @Environment(\.dynamicTypeSize)
    private var dynamicTypeSize

    /// The largest text sizes need the full width; the symbol moves above the text
    /// and the chevron goes.
    private var iconAndTextLayout: AnyLayout {
        self.dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 14))
    }

    private var accessibilityLabel: String {
        [self.item.titleKey, self.item.subtitleKey]
            .map { NSLocalizedString($0, comment: "") }
            .joined(separator: ", ")
    }

    private func content(showsChevron: Bool) -> some View {
        HStack(alignment: .center, spacing: 14) {
            self.iconAndTextLayout {
                self.iconBubble
                VStack(alignment: .leading, spacing: 3) {
                    Text(LocalizedStringKey(self.item.titleKey))
                        .textStyle(.body, color: \.textPrimary)
                    Text(LocalizedStringKey(self.item.subtitleKey))
                        .textStyle(.caption, color: \.textSecondary)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if showsChevron, !self.dynamicTypeSize.isAccessibilitySize {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(self.theme.textSecondary)
                    .opacity(.opacitySecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var iconBubble: some View {
        ZStack {
            Circle()
                .fill(self.theme.accentBubbleBackground)
                .frame(width: 36, height: 36)
            Image(systemName: self.item.icon)
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(self.theme.interactive)
        }
    }
}

// MARK: - Card

/// Several rows on one card, separated by thin lines.
struct LibraryPathCard: View {
    // MARK: Internal

    let items: [LibraryPathItem]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(self.items.enumerated()), id: \.element.id) { index, item in
                LibraryPathRow(item: item)
                    .padding(14)
                    .overlay(alignment: .top) {
                        if index > 0 {
                            Rectangle()
                                .fill(self.theme.divider)
                                .frame(height: 0.5)
                                .padding(.horizontal, 14)
                        }
                    }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(self.theme.cardBackground.opacity(.opacitySecondary))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(self.theme.cardBorder, lineWidth: 0.5)
        )
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme
}
