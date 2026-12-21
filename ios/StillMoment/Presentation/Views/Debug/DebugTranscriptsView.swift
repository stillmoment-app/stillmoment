//
//  DebugTranscriptsView.swift
//  Still Moment
//
//  Presentation Layer (DEBUG only) - Gesprochener Text der Bibliothek zum Nachsehen (ios-067).
//
//  Zeigt je Meditation, wie weit die Erkennung ist, die gewaehlte Sprache und die Sicherheit
//  je angetesteter Sprache; ein Tipp zeigt den erkannten Text. Die echte Erkennung laeuft
//  nicht im Simulator, deshalb ist das der Ort fuer den manuellen Test am Geraet.
//
//  Kennt nur `MeditationTranscriptProviderProtocol` und die Bibliothek. Auf Geraeten ohne
//  Erkennung bleibt einfach alles offen.
//

#if DEBUG
import Combine
import OSLog
import SwiftUI

// MARK: - Model

@MainActor
final class DebugTranscriptsModel: ObservableObject {
    // MARK: Lifecycle

    init(services: DebugTranscriptsView.Services) {
        self.transcriptProvider = services.transcriptProvider
        self.meditationService = services.meditationService
        self.transcriptProvider.snapshotPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] snapshot in
                self?.snapshot = snapshot
            }
            .store(in: &self.cancellables)
    }

    // MARK: Internal

    @Published private(set) var meditations: [GuidedMeditation] = []
    @Published private(set) var snapshot = TranscriptSnapshot.empty

    func load() {
        do {
            self.meditations = try self.meditationService.loadMeditations()
                .sorted { $0.dateAdded > $1.dateAdded }
        } catch {
            Logger.viewModel.error("Debug transcripts: failed to load the library", error: error)
        }
    }

    /// Verwirft den gespeicherten Text und laesst die Meditation neu erkennen.
    func recognizeAgain(_ meditation: GuidedMeditation) {
        self.transcriptProvider.remove(id: meditation.id)
        self.transcriptProvider.keepTranscribed(self.meditations)
    }

    func stateLabel(for meditation: GuidedMeditation) -> String {
        switch self.snapshot.states[meditation.id] {
        case .none:
            "offen"
        case let .open(attempts):
            "offen, \(attempts) Fehlversuch(e)"
        case let .done(language, probes):
            "fertig · \(language.rawValue) · " + probes
                .map { String(format: "%@ %.2f", $0.language.rawValue, $0.confidence) }
                .joined(separator: ", ")
        case .failed:
            "fehlgeschlagen (aufgegeben)"
        case .skipped:
            "uebersprungen (keine Audiodatei)"
        }
    }

    func spokenText(for meditation: GuidedMeditation) -> String? {
        self.snapshot.spokenTexts[meditation.id]?.original
    }

    // MARK: Private

    private let transcriptProvider: MeditationTranscriptProviderProtocol
    private let meditationService: GuidedMeditationServiceProtocol
    private var cancellables = Set<AnyCancellable>()
}

// MARK: - View

struct DebugTranscriptsView: View {
    // MARK: Lifecycle

    init(services: Services) {
        _model = StateObject(wrappedValue: DebugTranscriptsModel(services: services))
    }

    // MARK: Internal

    /// Was der Bildschirm braucht, vom Aufrufer durchgereicht.
    struct Services {
        let transcriptProvider: MeditationTranscriptProviderProtocol
        let meditationService: GuidedMeditationServiceProtocol
    }

    var body: some View {
        List(self.model.meditations) { meditation in
            NavigationLink {
                self.detail(for: meditation)
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(meditation.name)
                        .font(.body)
                    Text(self.model.stateLabel(for: meditation))
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Transkripte")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { self.model.load() }
    }

    // MARK: Private

    @StateObject private var model: DebugTranscriptsModel

    private func detail(for meditation: GuidedMeditation) -> some View {
        Form {
            Section("Stand") {
                Text(self.model.stateLabel(for: meditation))
                    .font(.caption.monospacedDigit())
                Button("Erneut erkennen") {
                    self.model.recognizeAgain(meditation)
                }
            }
            Section("Erkannter Text") {
                Text(self.model.spokenText(for: meditation) ?? "—")
                    .font(.footnote)
                    .textSelection(.enabled)
            }
        }
        .navigationTitle(meditation.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
#endif
