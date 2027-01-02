//
//  RecommendationsView.swift
//  Still Moment
//
//  Presentation Layer - Curated list of free meditation sources, grouped by language.
//

import SwiftUI

/// Lists curated, free meditation sources. A tap shows how to get a recording from that source.
///
/// Source content lives in `meditation_sources.json`. The sources of the user's own language
/// (first group) are shown open; every other language follows as a collapsed row (shared-137).
struct RecommendationsView: View {
    // MARK: Internal

    let groups: [MeditationSourceGroup]
    let languageName: (String) -> String
    let onOpenSource: (MeditationSource) -> Void

    var body: some View {
        LibraryHelpPage(titleKey: "guided_meditations.recommendations.title") {
            Text("guided_meditations.recommendations.intro")
                .textStyle(.caption, color: \.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8)
            self.sourceGroups
        }
    }

    // MARK: Private

    /// Language codes whose collapsed row the user has opened. Every opening of the
    /// page starts collapsed; nothing is stored.
    @State private var expandedLanguageCodes: Set<String> = []

    private var sourceGroups: some View {
        VStack(spacing: 0) {
            if let ownGroup = self.groups.first {
                MeditationSourceCard(group: ownGroup, onTap: self.onOpenSource)
            }
            ForEach(self.groups.dropFirst(), id: \.languageCode) { group in
                OtherLanguageSourcesSection(
                    group: group,
                    languageName: self.languageName(group.languageCode),
                    isExpanded: self.expansionBinding(for: group.languageCode),
                    onTapSource: self.onOpenSource
                )
            }
        }
    }

    private func expansionBinding(for languageCode: String) -> Binding<Bool> {
        Binding(
            get: { self.expandedLanguageCodes.contains(languageCode) },
            set: { isExpanded in
                if isExpanded {
                    self.expandedLanguageCodes.insert(languageCode)
                } else {
                    self.expandedLanguageCodes.remove(languageCode)
                }
            }
        )
    }
}
