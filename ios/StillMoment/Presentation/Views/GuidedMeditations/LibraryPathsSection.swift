//
//  LibraryPathsSection.swift
//  Still Moment
//
//  Presentation Layer - The ways on, below the meditations or instead of them
//

import SwiftUI

/// The ways on, as list rows. Shows nothing if the state knows none.
struct LibraryPathsSection: View {
    // MARK: Internal

    let state: LibraryContentState
    let onFollow: (LibraryPath) -> Void

    var body: some View {
        if !self.state.paths.isEmpty {
            Section {
                ForEach(self.items) { item in
                    LibraryPathRow(item: item)
                        .padding(.vertical, 4)
                        .listRowSeparatorTint(self.theme.divider)
                        .cardRowBackground()
                }
            } header: {
                Text("guided_meditations.path.section")
                    .textStyle(.section, color: self.headingColor)
                    .textCase(nil)
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme

    /// In the empty library the heading is the first thing to read, in place of the intro.
    private var headingColor: KeyPath<ThemeColors, Color> {
        self.state == .empty ? \.textPrimary : \.sectionHeading
    }

    private var items: [LibraryPathItem] {
        self.state.paths.map { path in
            LibraryPathItem(path: path, id: "library.path.\(path.rawValue)") {
                self.onFollow(path)
            }
        }
    }
}
