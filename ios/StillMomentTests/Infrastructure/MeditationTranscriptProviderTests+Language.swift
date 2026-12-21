//
//  MeditationTranscriptProviderTests+Language.swift
//  Still Moment
//
//  ios-067: Die Sprache des gesprochenen Texts wird ohne Zutun gewaehlt.
//

import XCTest
@testable import StillMoment

extension MeditationTranscriptProviderTests {
    func testBothLanguagesAreProbedThenTheMoreConfidentOneIsRecognizedInFull() async {
        // Given — the device recognizes German and English, the app runs in German
        self.engine.availabilities = [.german: .ready, .english: .ready]
        let meditation = self.makeMeditation("rock.mp3")

        // When — the probe of the first minutes is far more confident in English
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(1)
        self.engine.finish(text: "a rog bei se", confidence: 0.3)
        await self.waitForRun(2)
        self.engine.finish(text: "A rock by", confidence: 0.9)
        await self.waitForRun(3)
        self.engine.finish(text: "A rock by the sea", confidence: 0.95)

        // Then — the app language was probed first, only the winner was recognized in full
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        // (probes cover the first three minutes)
        XCTAssertEqual(self.engine.calls, [
            .init(fileName: "rock.mp3", language: .german, timeLimit: 180),
            .init(fileName: "rock.mp3", language: .english, timeLimit: 180),
            .init(fileName: "rock.mp3", language: .english, timeLimit: nil)
        ])
        XCTAssertEqual(self.snapshot.spokenTexts[meditation.id]?.original, "A rock by the sea")
        XCTAssertEqual(
            self.snapshot.states[meditation.id],
            .done(language: .english, probes: [
                TranscriptProbe(language: .german, confidence: 0.3),
                TranscriptProbe(language: .english, confidence: 0.9)
            ])
        )
    }

    func testTheOnlyLanguageTheDeviceKnowsIsTakenWithoutProbing() async {
        // Given — the device recognizes English only, the app runs in German
        self.engine.availabilities = [.english: .ready]
        let meditation = self.makeMeditation("rock.mp3")

        // When
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(1)
        self.engine.finish(text: "A rock by the sea", confidence: 0.7)

        // Then
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.engine.calls, [.init(fileName: "rock.mp3", language: .english, timeLimit: nil)])
        XCTAssertEqual(
            self.snapshot.states[meditation.id],
            .done(language: .english, probes: [TranscriptProbe(language: .english, confidence: 0.7)])
        )
    }

    func testALanguageWhoseModelIsNotLoadedYetIsProbedFirst() async {
        // Given — English is supported, its language model is just not on the device yet
        self.engine.availabilities = [.german: .ready, .english: .languageModelMissing]
        let meditation = self.makeMeditation("fels.mp3")

        // When — the engine loads the model on its own; German turns out to be more confident
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(1)
        self.engine.finish(text: "ine felsen am mere", confidence: 0.2)
        await self.waitForRun(2)
        self.engine.finish(text: "Ein Felsen am", confidence: 0.9)
        await self.waitForRun(3)
        self.engine.finish(text: "Ein Felsen am Meer", confidence: 0.9)

        // Then — the language that may turn out to be unavailable was asked for before any
        // other work was done; what is stored does not show the order of the probes
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.engine.calls, [
            .init(fileName: "fels.mp3", language: .english, timeLimit: 180),
            .init(fileName: "fels.mp3", language: .german, timeLimit: 180),
            .init(fileName: "fels.mp3", language: .german, timeLimit: nil)
        ])
        XCTAssertEqual(
            self.snapshot.states[meditation.id],
            .done(language: .german, probes: [
                TranscriptProbe(language: .german, confidence: 0.9),
                TranscriptProbe(language: .english, confidence: 0.2)
            ])
        )
    }

    func testALanguageModelThatCannotBeLoadedCostsNoWork() async {
        // Given — German is ready; the English model is missing and cannot be loaded (offline)
        self.engine.availabilities = [.german: .ready, .english: .languageModelMissing]
        let meditation = self.makeMeditation()

        // When — on two occasions the engine reports that the model is not available
        for run in 1...2 {
            self.sut.keepTranscribed([meditation])
            await self.waitForRun(run)
            self.engine.fail(with: TranscriptionError.languageModelUnavailable)
        }
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(3)

        // Then — the ready language was never recognized in vain, and no attempt was counted
        XCTAssertEqual(self.engine.calls.map(\.language), [.english, .english, .english])
        XCTAssertNil(self.snapshot.states[meditation.id])
        XCTAssertFalse(self.hasStoredFile(for: meditation))
    }

    // MARK: - Vorspann und Aufnahmen ohne Sprache

    func testAMeditationThatBeginsWithLongIntroMusicStillGetsItsLanguage() async {
        // Given — both languages available; the speaker only begins after nearly seven minutes
        self.engine.availabilities = [.german: .ready, .english: .ready]
        let meditation = self.makeMeditation("intro.mp3")

        // When — the probes count from the first spoken word, so both have something to judge
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(1)
        self.engine.finish(text: "a rog bei se", confidence: 0.3, speechStartsAt: 400)
        await self.waitForRun(2)
        self.engine.finish(text: "A rock by", confidence: 0.9, speechStartsAt: 400)
        await self.waitForRun(3)
        self.engine.finish(text: "A rock by the sea", confidence: 0.95, speechStartsAt: 400)

        // Then — the more confident language wins, not simply the app language
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.engine.calls.map(\.language), [.german, .english, .english])
        XCTAssertEqual(self.snapshot.spokenTexts[meditation.id]?.original, "A rock by the sea")
    }

    func testAFileWithoutSpeechIsAnalysedOnlyOnce() async {
        // Given — both languages available; the newest file is pure music
        self.engine.availabilities = [.german: .ready, .english: .ready]
        let music = self.makeMeditation("music.mp3", addedAt: 2)
        let other = self.makeMeditation("other.mp3", addedAt: 1)

        // When — the first probe finds no speech; to know that, it went through the whole file
        self.sut.keepTranscribed([music, other])
        await self.waitForRun(1)
        self.engine.finishWithoutSpeech()

        // Then — the file is done with an empty text: no second probe and no full run follow,
        // the next job is the other meditation
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls, [
            .init(fileName: "music.mp3", language: .german, timeLimit: 180),
            .init(fileName: "other.mp3", language: .german, timeLimit: 180)
        ])
        XCTAssertEqual(self.snapshot.spokenTexts[music.id]?.original, "")
        XCTAssertEqual(
            self.snapshot.states[music.id],
            .done(language: .german, probes: [TranscriptProbe(language: .german, confidence: 0)])
        )
    }

    func testAFileWithoutSpeechIsNotAnalysedAgainAfterRestart() async {
        // Given — a file without speech was analysed once
        self.engine.availabilities = [.german: .ready, .english: .ready]
        let music = self.makeMeditation("music.mp3", addedAt: 2)
        self.sut.keepTranscribed([music])
        await self.waitForRun(1)
        self.engine.finishWithoutSpeech()
        await self.waitUntil("music done") { self.snapshot.states[music.id] != nil }

        // When — the app starts again and the library is caught up
        self.startProvider()
        self.sut.keepTranscribed([music, self.makeMeditation("other.mp3", addedAt: 1)])

        // Then — only the other meditation is recognized
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["music.mp3", "other.mp3"])
    }

    func testAvailabilityIsAskedAgainBeforeEveryJob() async {
        // Given — two meditations, one language available
        let library = [self.makeMeditation("a.mp3"), self.makeMeditation("b.mp3")]

        // When
        self.sut.keepTranscribed(library)
        await self.waitForRun(1)
        self.engine.finish()
        await self.waitForRun(2)

        // Then — both languages were asked for before each of the two jobs
        XCTAssertEqual(self.engine.availabilityQueries, [.german, .english, .german, .english])
    }
}
