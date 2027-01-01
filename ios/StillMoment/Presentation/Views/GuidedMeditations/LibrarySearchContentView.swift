//
//  LibrarySearchContentView.swift
//  Still Moment
//
//  Presentation - Rendert die 4 Suchzustaende (ios-041, refaktoriert ios-051).
//
//  Liest ausschliesslich `viewModel.searchState` und rendert den passenden
//  State. Das `isSearching`-Flag wird seit ios-051 vom Header via `@FocusState`
//  direkt am ViewModel gesetzt — kein `@Environment(\.isSearching)` mehr noetig.
//

import SwiftUI

struct LibrarySearchContentView<IdleContent: View>: View {
    @ObservedObject var viewModel: GuidedMeditationsListViewModel
    let onOpenMeditation: (GuidedMeditation) -> Void
    let onStartPreview: (GuidedMeditation) -> Void
    let onStopPreview: () -> Void
    let onSeekPreview: (TimeInterval) -> Void
    let onEditMeditation: (GuidedMeditation) -> Void
    let onDeleteMeditation: (GuidedMeditation) -> Void
    @ViewBuilder let idleContent: () -> IdleContent

    var body: some View {
        switch self.viewModel.searchState {
        case .idle:
            self.idleContent()
        case .history:
            SearchHistoryListView(
                history: self.viewModel.searchHistory,
                onSelect: { term in
                    self.viewModel.selectHistoryEntry(term)
                },
                onClear: {
                    self.viewModel.clearHistory()
                }
            )
        case .filtered,
             .results:
            SearchResultsListView(
                meditations: self.viewModel.visibleMeditations,
                totalCount: self.viewModel.meditations.count,
                query: self.viewModel.searchQuery,
                snippets: self.viewModel.searchSnippets,
                highlightedMeditationId: self.viewModel.highlightedMeditationId,
                previewingMeditationId: self.viewModel.previewingMeditationId,
                previewCurrentTime: self.viewModel.previewCurrentTime,
                previewDuration: self.viewModel.previewDuration,
                onOpenMeditation: { meditation in
                    self.viewModel.recordSearchCommittedByOpening()
                    self.onOpenMeditation(meditation)
                },
                onStartPreview: self.onStartPreview,
                onStopPreview: self.onStopPreview,
                onSeekPreview: self.onSeekPreview,
                onEditMeditation: self.onEditMeditation,
                onDeleteMeditation: self.onDeleteMeditation
            )
        case .empty:
            SearchEmptyStateView(
                query: self.viewModel.trimmedSearchQuery,
                activeFilter: self.viewModel.isFilterActive ? self.viewModel.durationFilter : nil
            ) {
                self.viewModel.resetSearchAndFilter()
            }
        }
    }
}
