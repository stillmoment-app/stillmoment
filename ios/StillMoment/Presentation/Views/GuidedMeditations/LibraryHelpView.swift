//
//  LibraryHelpView.swift
//  Still Moment
//
//  Presentation Layer - Help for a library that is already filled
//

import SwiftUI

/// The two ways on, and how to edit or delete a meditation.
struct LibraryHelpView: View {
    // MARK: Internal

    let onOpenPath: (LibraryPath) -> Void

    var body: some View {
        LibraryHelpPage(titleKey: "guided_meditations.help.title") {
            self.sectionTitle("guided_meditations.path.section")
            LibraryPathCard(items: [LibraryPath.find, .own].map { path in
                LibraryPathItem(path: path, id: "library.help.path.\(path.rawValue)") {
                    self.onOpenPath(path)
                }
            })
            .padding(.bottom, 16)

            self.sectionTitle("guided_meditations.help.collection")
            LibraryPathCard(items: [
                self.hint("edit", icon: "square.and.pencil"),
                self.hint("delete", icon: "trash")
            ])
        }
    }

    // MARK: Private

    private func sectionTitle(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .textStyle(.section, color: \.sectionHeading)
            .accessibilityAddTraits(.isHeader)
    }

    private func hint(_ name: String, icon: String) -> LibraryPathItem {
        LibraryPathItem(
            id: "library.help.hint.\(name)",
            icon: icon,
            titleKey: "guided_meditations.help.\(name).title",
            subtitleKey: "guided_meditations.help.\(name).subtitle"
        )
    }
}

// MARK: - Page

/// Frame of the help pages: title in the bar, content that scrolls below it.
struct LibraryHelpPage<Content: View>: View {
    // MARK: Internal

    let titleKey: LocalizedStringKey
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            self.theme.backgroundGradient
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 12, content: self.content)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 22)
                    .padding(.top, 16)
            }
            .screenScrollEdges()
        }
        .screenTitleBar(self.titleKey)
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme
}

// MARK: - Previews

#if DEBUG
@available(iOS 17.0, *)
#Preview("Help") {
    ThemeRootView {
        NavigationStack {
            LibraryHelpView { _ in }
        }
    }
}
#endif
