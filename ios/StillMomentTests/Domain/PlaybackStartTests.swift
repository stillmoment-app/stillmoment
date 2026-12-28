//
//  PlaybackStartTests.swift
//  Still Moment
//
//  Unit tests for PlaybackStart — where the pre-roll and the loading of the audio meet (ios-071)
//

import XCTest
@testable import StillMoment

final class PlaybackStartTests: XCTestCase {
    // MARK: - The audio is loaded before the pre-roll is over (the usual case)

    func testAudioLoadedDuringPreRoll_doesNotBeginPlayback() {
        // Given: the player just opened, the pre-roll runs
        let start = PlaybackStart()

        // When: the audio file is loaded
        let loaded = start.reduce(.audioReady)

        // Then: nothing begins — the pre-roll is not over
        XCTAssertNil(loaded.effect)
        XCTAssertFalse(loaded.next.isAwaitingAudio)
    }

    func testPreRollEnds_afterAudioLoaded_beginsPlayback() {
        // Given
        let loaded = PlaybackStart().reduce(.audioReady).next

        // When: the pre-roll is over
        let requested = loaded.reduce(.audioRequested)

        // Then
        XCTAssertEqual(requested.effect, .beginPlayback)
        XCTAssertFalse(requested.next.isAwaitingAudio)
    }

    // MARK: - The pre-roll is over before the audio is loaded

    func testPreRollEnds_whileAudioStillLoads_waitsForTheAudio() {
        // When
        let requested = PlaybackStart().reduce(.audioRequested)

        // Then: no playback yet, the start waits
        XCTAssertNil(requested.effect)
        XCTAssertTrue(requested.next.isAwaitingAudio)
    }

    func testAudioLoaded_whileStartWaits_beginsPlaybackOnce() {
        // Given
        let waiting = PlaybackStart().reduce(.audioRequested).next

        // When
        let loaded = waiting.reduce(.audioReady)

        // Then: playback begins, and a second report of the loaded audio begins nothing more
        XCTAssertEqual(loaded.effect, .beginPlayback)
        XCTAssertFalse(loaded.next.isAwaitingAudio)
        XCTAssertNil(loaded.next.reduce(.audioReady).effect)
    }

    // MARK: - Loading fails

    func testLoadFails_duringPreRoll_reportsTheFailure() {
        // When
        let failed = PlaybackStart().reduce(.loadFailed(.unreadable))

        // Then
        XCTAssertEqual(failed.effect, .reportLoadFailure(.unreadable))
        XCTAssertEqual(failed.next.loadFailure, .unreadable)
    }

    func testLoadFails_whileStartWaits_reportsTheFailureAndStopsWaiting() {
        // Given
        let waiting = PlaybackStart().reduce(.audioRequested).next

        // When
        let failed = waiting.reduce(.loadFailed(.fileMissing))

        // Then
        XCTAssertEqual(failed.effect, .reportLoadFailure(.fileMissing))
        XCTAssertFalse(failed.next.isAwaitingAudio)
    }

    func testAudioRequested_afterLoadFailed_reportsTheFailureAgain() {
        // Given
        let failed = PlaybackStart().reduce(.loadFailed(.unreadable)).next

        // When: the user taps Play
        let requested = failed.reduce(.audioRequested)

        // Then: the failure is reported again, nothing waits
        XCTAssertEqual(requested.effect, .reportLoadFailure(.unreadable))
        XCTAssertFalse(requested.next.isAwaitingAudio)
    }

    func testLoadingStartsAgain_afterLoadFailed_forgetsTheFailure() {
        // Given
        let failed = PlaybackStart().reduce(.loadFailed(.unreadable)).next

        // When
        let reloading = failed.reduce(.loadingStarted).next

        // Then
        XCTAssertNil(reloading.loadFailure)
        XCTAssertEqual(reloading.reduce(.audioReady).next.reduce(.audioRequested).effect, .beginPlayback)
    }

    // MARK: - An interruption aborts the pre-roll

    func testRequestWithdrawn_whileStartWaits_audioLoadedBeginsNothing() {
        // Given: the start waited, then a phone call aborted the pre-roll
        let withdrawn = PlaybackStart().reduce(.audioRequested).next.reduce(.requestWithdrawn).next

        // When
        let loaded = withdrawn.reduce(.audioReady)

        // Then
        XCTAssertFalse(withdrawn.isAwaitingAudio)
        XCTAssertNil(loaded.effect)
    }

    func testPreRollRunsAgain_afterRequestWithdrawn_beginsPlaybackOnce() {
        // Given: aborted while waiting, loaded in the meantime
        let loaded = PlaybackStart()
            .reduce(.audioRequested).next
            .reduce(.requestWithdrawn).next
            .reduce(.audioReady).next

        // When: the pre-roll ran again and is over
        let requested = loaded.reduce(.audioRequested)

        // Then
        XCTAssertEqual(requested.effect, .beginPlayback)
    }

    // MARK: - The player is closed

    func testClosed_nothingHasAnEffectAnymore() {
        // Given: the player was closed while the start waited for the audio
        let closed = PlaybackStart().reduce(.audioRequested).next.reduce(.closed)

        // Then
        XCTAssertNil(closed.effect)
        XCTAssertTrue(closed.next.isClosed)
        XCTAssertFalse(closed.next.isAwaitingAudio)
        for event in Self.allEvents {
            let after = closed.next.reduce(event)
            XCTAssertNil(after.effect, "\(event) after closing")
            XCTAssertEqual(after.next, closed.next, "\(event) after closing")
        }
    }

    // MARK: - Any order of events

    func testAnyOrderOfEvents_playbackBeginsOnlyOnRequestWithLoadedAudio() {
        for events in Self.sequences(ofLength: 5) {
            var start = PlaybackStart()
            var facts = Facts()

            for event in events {
                let transition = start.reduce(event)
                facts.note(event)

                if transition.effect == .beginPlayback {
                    facts.beginCount += 1
                    XCTAssertTrue(facts.audioIsLoaded, "Began without loaded audio: \(events)")
                    XCTAssertTrue(facts.requestIsOpen, "Began without an open request: \(events)")
                    XCTAssertFalse(facts.isClosed, "Began after closing: \(events)")
                    XCTAssertLessThanOrEqual(facts.beginCount, facts.requestCount, "Began twice: \(events)")
                    facts.requestIsOpen = false
                }
                if facts.isClosed {
                    XCTAssertNil(transition.effect, "Effect after closing: \(events)")
                }
                start = transition.next
            }
        }
    }

    // MARK: Private

    /// What happened so far, told without the model: the independent side of the comparison.
    private struct Facts {
        var audioIsLoaded = false
        var requestIsOpen = false
        var isClosed = false
        var requestCount = 0
        var beginCount = 0

        mutating func note(_ event: PlaybackStart.Event) {
            guard !self.isClosed else {
                return
            }
            switch event {
            case .loadingStarted:
                self.audioIsLoaded = false
            case .audioReady:
                self.audioIsLoaded = true
            case .loadFailed:
                self.audioIsLoaded = false
                self.requestIsOpen = false
            case .audioRequested:
                self.requestIsOpen = true
                self.requestCount += 1
            case .requestWithdrawn:
                self.requestIsOpen = false
            case .closed:
                self.isClosed = true
            }
        }
    }

    private static let allEvents: [PlaybackStart.Event] = [
        .loadingStarted,
        .audioReady,
        .loadFailed(.unreadable),
        .audioRequested,
        .requestWithdrawn,
        .closed
    ]

    private static func sequences(ofLength length: Int) -> [[PlaybackStart.Event]] {
        guard length > 0 else {
            return [[]]
        }
        return self.sequences(ofLength: length - 1).flatMap { shorter in
            self.allEvents.map { shorter + [$0] }
        }
    }
}
