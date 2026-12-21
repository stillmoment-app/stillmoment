//
//  MeditationTranscriptProviderTests+Conditions.swift
//  Still Moment
//
//  ios-067: Erkannt wird nur, solange das Geraet es gerade vertraegt: bei offener App oder
//  waehrend einer Meditation, auch bei gesperrtem Bildschirm.
//

import XCTest
@testable import StillMoment

extension MeditationTranscriptProviderTests {
    func testStartingTimerMeditationOrPreviewDoesNotCancelTheRunningJob() async {
        // Given — a recognition is in progress in the open app
        let meditation = self.makeMeditation("lang.mp3")
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(1)

        // When — the user starts something that plays
        self.conditions.change(to: MockDeviceConditionsProvider.favourable.with(isAudioSessionActive: true))

        // Then — the recognition goes on and gets through
        self.engine.finish(text: "Der Atem kommt und geht")
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.engine.calls.count, 1)
    }

    func testRecognitionContinuesDuringAMeditationWithTheScreenLocked() async {
        // Given — a recognition is in progress
        let first = self.makeMeditation("first.mp3", addedAt: 2)
        let second = self.makeMeditation("second.mp3", addedAt: 1)
        self.sut.keepTranscribed([first, second])
        await self.waitForRun(1)

        // When — a meditation runs and the user locks the screen
        self.conditions.change(to: MockDeviceConditionsProvider.meditationWithScreenLocked)

        // Then — the job is not cancelled, and the next one follows
        self.engine.finish(text: "Der Atem kommt und geht")
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["first.mp3", "second.mp3"])
    }

    func testAnImportIsRecognizedDuringAMeditationWithTheScreenLocked() async {
        // Given — a meditation runs with the screen locked before anything is to be recognized
        self.conditions.change(to: MockDeviceConditionsProvider.meditationWithScreenLocked)

        // When — the library reports a meditation without spoken text
        self.sut.keepTranscribed([self.makeMeditation("new.mp3")])

        // Then — it is recognized right away
        await self.waitForRun(1)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["new.mp3"])
    }

    func testAMeditationEndingWithTheScreenLockedCancelsTheJobWithoutAFailedAttempt() async {
        // Given — recognition runs during a meditation with the screen locked
        self.conditions.change(to: MockDeviceConditionsProvider.meditationWithScreenLocked)
        let meditation = self.makeMeditation("long.mp3")
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(1)

        // When — the meditation ends while the screen stays locked
        self.conditions.change(to: MockDeviceConditionsProvider.inBackground)

        // Then — the job is cancelled, and that is not a failed attempt
        await self.waitUntil("run cancelled") { self.engine.runsInProgress == 0 }
        XCTAssertNil(self.snapshot.states[meditation.id])

        // When — the user returns to the app
        self.conditions.change(to: MockDeviceConditionsProvider.favourable)

        // Then — the job starts again and gets through
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["long.mp3", "long.mp3"])
        self.engine.finish(text: "Der Atem kommt und geht")
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
    }

    func testLowPowerModeCancelsTheJobEvenDuringAMeditation() async {
        // Given — recognition runs during a meditation with the screen locked
        self.conditions.change(to: MockDeviceConditionsProvider.meditationWithScreenLocked)
        self.sut.keepTranscribed([self.makeMeditation()])
        await self.waitForRun(1)

        // When — Low Power Mode is switched on
        self.conditions.change(
            to: MockDeviceConditionsProvider.meditationWithScreenLocked.with(isLowPowerModeEnabled: true)
        )

        // Then
        await self.waitUntil("run cancelled") { self.engine.runsInProgress == 0 }
    }

    func testLeavingTheAppCancelsTheJobAndItStartsOverAfterwards() async {
        // Given — both languages available, the second probe is in progress
        self.engine.availabilities = [.german: .ready, .english: .ready]
        let meditation = self.makeMeditation("lang.mp3")
        self.sut.keepTranscribed([meditation])
        await self.waitForRun(1)
        self.engine.finish(confidence: 0.9)
        await self.waitForRun(2)

        // When — the user leaves the app while nothing plays
        self.conditions.change(to: MockDeviceConditionsProvider.inBackground)

        // Then — the running recognition is cancelled and nothing new begins
        await self.waitUntil("run cancelled") { self.engine.runsInProgress == 0 }
        XCTAssertEqual(self.engine.calls.count, 2)

        // When — the user comes back
        self.conditions.change(to: MockDeviceConditionsProvider.favourable)

        // Then — the job starts over from the first probe and gets through
        await self.waitForRun(3)
        XCTAssertEqual(self.engine.calls.last, .init(fileName: "lang.mp3", language: .german, timeLimit: 180))
        self.engine.finish(confidence: 0.9)
        await self.waitForRun(4)
        self.engine.finish(confidence: 0.2)
        await self.waitForRun(5)
        self.engine.finish(text: "Der Atem kommt und geht")
        await self.waitUntil("spoken text published") { self.snapshot.spokenTexts[meditation.id] != nil }
        XCTAssertEqual(self.snapshot.spokenTexts[meditation.id]?.original, "Der Atem kommt und geht")
    }

    func testAnInterruptedMeditationGoesToTheBackOfTheLine() async {
        // Given — the newest meditation is long; leaving the app interrupts its recognition
        let long = self.makeMeditation("long.mp3", addedAt: 3)
        let second = self.makeMeditation("second.mp3", addedAt: 2)
        let third = self.makeMeditation("third.mp3", addedAt: 1)
        self.sut.keepTranscribed([long, second, third])
        await self.waitForRun(1)
        self.conditions.change(to: MockDeviceConditionsProvider.inBackground)
        await self.waitUntil("run cancelled") { self.engine.runsInProgress == 0 }

        // When — the user comes back and recognition goes on
        self.conditions.change(to: MockDeviceConditionsProvider.favourable)
        await self.waitForRun(2)
        self.engine.finish()
        await self.waitForRun(3)
        self.engine.finish()
        await self.waitForRun(4)

        // Then — everything else had its turn before the interrupted one is tried again
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["long.mp3", "second.mp3", "third.mp3", "long.mp3"])
    }

    func testInLowPowerModeAnImportStaysOpenUntilTheModeIsOff() async {
        // Given — the app starts in Low Power Mode with one text stored earlier
        let known = self.makeMeditation("known.mp3")
        await self.recognize(known)
        self.conditions = MockDeviceConditionsProvider(DeviceConditions(
            isAppInForeground: true,
            isAudioSessionActive: false,
            isLowPowerModeEnabled: true,
            thermalState: .nominal
        ))
        self.startProvider()
        await self.waitUntil("stored text published") { self.snapshot.spokenTexts[known.id] != nil }

        // When — first one meditation is imported, then a second one
        let first = self.makeMeditation("first.mp3", addedAt: 1)
        let second = self.makeMeditation("second.mp3", addedAt: 2)
        self.sut.keepTranscribed([known, first])
        self.sut.keepTranscribed([known, first, second])

        // Then — nothing began in between: once the mode is off, the newest import is the first job
        self.conditions.change(to: MockDeviceConditionsProvider.favourable)
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["known.mp3", "second.mp3"])
    }

    func testNothingStartsWhileTheAppIsInTheBackgroundWithoutAudio() async {
        // Given — a job is in progress when the user leaves the app
        let running = self.makeMeditation("running.mp3", addedAt: 1)
        self.sut.keepTranscribed([running])
        await self.waitForRun(1)
        self.conditions.change(to: MockDeviceConditionsProvider.inBackground)
        await self.waitUntil("run cancelled") { self.engine.runsInProgress == 0 }

        // When — a file shared into the app is imported while it is still in the background
        let shared = self.makeMeditation("shared.mp3", addedAt: 2)
        self.sut.keepTranscribed([running, shared])

        // Then — recognition only continues when the app is open again
        self.conditions.change(to: MockDeviceConditionsProvider.favourable)
        await self.waitForRun(2)
        XCTAssertEqual(self.engine.calls.map(\.fileName), ["running.mp3", "shared.mp3"])
    }
}
