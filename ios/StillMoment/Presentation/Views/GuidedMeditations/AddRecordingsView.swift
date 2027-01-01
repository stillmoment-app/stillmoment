//
//  AddRecordingsView.swift
//  Still Moment
//
//  Presentation Layer - Asks where the recording is and leads to the matching guide
//

import SwiftUI

struct AddRecordingsView: View {
    // MARK: Internal

    let onOpenGuide: (ImportGuide) -> Void

    var body: some View {
        LibraryHelpPage(titleKey: "guided_meditations.addRecordings.title") {
            Text("guided_meditations.addRecordings.question")
                .textStyle(.section, color: \.sectionHeading)
                .accessibilityAddTraits(.isHeader)
            LibraryPathCard(items: [
                self.item(.files, icon: "folder"),
                self.item(.website, icon: "safari"),
                self.item(.podcast, icon: "antenna.radiowaves.left.and.right")
            ])
        }
    }

    // MARK: Private

    private func item(_ guide: ImportGuide, icon: String) -> LibraryPathItem {
        LibraryPathItem(
            id: "library.addRecordings.\(guide.rawValue)",
            icon: icon,
            titleKey: "guided_meditations.addRecordings.\(guide.rawValue).title",
            subtitleKey: "guided_meditations.addRecordings.\(guide.rawValue).subtitle"
        ) {
            self.onOpenGuide(guide)
        }
    }
}

// MARK: - Previews

#if DEBUG
@available(iOS 17.0, *)
#Preview("Add Recordings") {
    ThemeRootView {
        NavigationStack {
            AddRecordingsView { _ in }
        }
    }
}
#endif
