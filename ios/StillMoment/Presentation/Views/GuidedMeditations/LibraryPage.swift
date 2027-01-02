//
//  LibraryPage.swift
//  Still Moment
//
//  Presentation Layer - The page that belongs to an entry on the stack of the library
//

import SwiftUI

struct LibraryPage: View {
    // MARK: Internal

    let route: LibraryRoute
    @ObservedObject var viewModel: GuidedMeditationsListViewModel
    let dependencies: AppDependencies
    let preparationTimeSeconds: Int?

    var body: some View {
        switch self.route {
        case let .player(meditation):
            GuidedMeditationPlayerView(
                meditation: meditation,
                preparationTimeSeconds: self.preparationTimeSeconds,
                dependencies: self.dependencies
            ) {
                self.viewModel.closePlayer()
            }
        case .editor:
            self.editor
                .onAppear { self.viewModel.isEditorOnScreen = true }
                .onDisappear { self.viewModel.isEditorOnScreen = false }
        case .recommendations:
            RecommendationsView(
                groups: self.viewModel.recommendedSources(languageCode: self.languageCode),
                languageName: { code in
                    self.viewModel.sourceLanguageName(for: code, userLanguageCode: self.languageCode)
                },
                onOpenSource: { source in
                    self.viewModel.open(.sourceGuide(source))
                }
            )
        case .addRecordings:
            AddRecordingsView { guide in
                self.viewModel.open(.guide(guide))
            }
        case .help:
            LibraryHelpView { path in
                self.viewModel.follow(path)
            }
        case let .guide(guide):
            ImportGuideView(guide: guide, isImporting: self.viewModel.isImportingFile) { url in
                Task {
                    await self.viewModel.importMeditation(from: url)
                }
            }
        case let .sourceGuide(source):
            ImportGuideView(source: source) {
                self.openURL(source.url)
                self.viewModel.returnToLibrary()
            }
        }
    }

    // MARK: Private

    @Environment(\.openURL)
    private var openURL

    private var languageCode: String {
        Locale.current.language.languageCode?.identifier ?? "en"
    }

    private var editor: some View {
        ThemeRootView {
            if let meditation = self.viewModel.meditationToEdit {
                GuidedMeditationEditSheet(
                    meditation: meditation,
                    mode: self.viewModel.pendingImport != nil ? .importMode : .edit,
                    availableTeachers: self.viewModel.uniqueTeachers,
                    audioService: self.dependencies.audioService,
                    waveformProvider: self.dependencies.waveformProvider,
                    meditationService: self.dependencies.meditationService,
                    praxisRepository: self.dependencies.praxisRepository,
                    onSave: { updated in
                        self.viewModel.handleEditSheetSave(updated)
                    },
                    onCancel: {
                        // Popping the screen flips `showingEditSheet`, whose onChange runs cancelImport.
                        self.viewModel.showingEditSheet = false
                    }
                )
            }
        }
    }
}
