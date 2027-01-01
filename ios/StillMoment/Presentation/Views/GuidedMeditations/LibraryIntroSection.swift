//
//  LibraryIntroSection.swift
//  Still Moment
//
//  Presentation Layer - The sentence that greets whoever only has the bundled meditation
//

import SwiftUI

/// One sentence above the meditation that says what the app is.
struct LibraryIntroSection: View {
    var body: some View {
        Section {
            Text("guided_meditations.intro")
                .textStyle(.section, color: \.textPrimary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                .accessibilityIdentifier("library.intro")
        }
    }
}
