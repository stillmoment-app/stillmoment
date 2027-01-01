//
//  RecommendationsViewModelTests.swift
//  Still Moment
//
//  Tests for the recommended sources on the library ViewModel.
//

import XCTest
@testable import StillMoment

@MainActor
final class RecommendationsViewModelTests: XCTestCase {
    // MARK: Internal

    // swiftlint:disable:next implicitly_unwrapped_optional
    var sut: GuidedMeditationsListViewModel!
    // swiftlint:disable:next implicitly_unwrapped_optional
    var mockMeditationSourceRepository: MockMeditationSourceRepository!

    override func setUp() {
        super.setUp()
        self.mockMeditationSourceRepository = MockMeditationSourceRepository()
        self.mockMeditationSourceRepository.sourcesByLanguage = [
            "de": [self.makeSource(id: "koeln")],
            "en": [self.makeSource(id: "tara-brach")]
        ]
        self.sut = GuidedMeditationsListViewModel(
            meditationService: MockGuidedMeditationService(),
            metadataService: MockAudioMetadataService(),
            audioService: MockAudioService(),
            meditationSourceRepository: self.mockMeditationSourceRepository,
            searchHistoryStore: MockSearchHistoryStore(),
            waveformProvider: MockWaveformProvider(),
            transcriptProvider: MockMeditationTranscriptProvider()
        )
    }

    override func tearDown() {
        self.sut = nil
        self.mockMeditationSourceRepository = nil
        super.tearDown()
    }

    func testGermanUserSeesGermanSourcesFirstAndEnglishBelow() {
        let groups = self.sut.recommendedSources(languageCode: "de")

        XCTAssertEqual(groups.map(\.languageCode), ["de", "en"])
        XCTAssertEqual(groups.first?.sources.map(\.id), ["koeln"])
    }

    func testUserWithLanguageWithoutSourcesSeesEnglishFirstAndGermanBelow() {
        let groups = self.sut.recommendedSources(languageCode: "fr")

        XCTAssertEqual(groups.map(\.languageCode), ["en", "de"])
    }

    func testOtherLanguageIsNamedInTheGermanUsersLanguage() {
        XCTAssertEqual(self.sut.sourceLanguageName(for: "en", userLanguageCode: "de"), "Englisch")
    }

    func testOtherLanguageIsNamedInEnglishForUserWithLanguageWithoutSources() {
        // A French device shows the English list, so names are English, too.
        XCTAssertEqual(self.sut.sourceLanguageName(for: "de", userLanguageCode: "fr"), "German")
    }

    // MARK: Private

    private func makeSource(id: String) -> MeditationSource {
        MeditationSource(
            id: id,
            name: id,
            offer: nil,
            description: "desc",
            host: "h",
            // swiftlint:disable:next force_unwrapping
            url: URL(string: "https://example.com/\(id)")!,
            guide: .website,
            isGoodStart: false
        )
    }
}
