//
//  DeviceConditionsTests.swift
//  Still Moment
//
//  Tests dafuer, wann gesprochener Text erkannt werden darf (ios-067).
//

import XCTest
@testable import StillMoment

final class DeviceConditionsTests: XCTestCase {
    // MARK: Internal

    func testRecognitionIsAllowedWhileTheAppIsOpenAndNothingPlays() {
        XCTAssertTrue(self.makeConditions().allowsTranscription)
    }

    func testRecognitionIsAllowedOnASlightlyWarmDevice() {
        XCTAssertTrue(self.makeConditions(thermalState: .fair).allowsTranscription)
    }

    func testRecognitionIsAllowedInTheOpenAppWhileSomethingPlays() {
        // Timer, guided meditation or preview in the foreground
        XCTAssertTrue(self.makeConditions(isAudioSessionActive: true).allowsTranscription)
    }

    func testRecognitionContinuesDuringAMeditationWithTheScreenLocked() {
        // A silent timer meditation or a guided meditation, also paused, keeps the app running
        XCTAssertTrue(self.makeConditions(isAppInForeground: false, isAudioSessionActive: true).allowsTranscription)
    }

    func testTheAppInTheBackgroundWithoutAudioHoldsRecognitionBack() {
        XCTAssertFalse(self.makeConditions(isAppInForeground: false).allowsTranscription)
    }

    func testNoRecognitionInLowPowerMode() {
        XCTAssertFalse(self.makeConditions(isLowPowerModeEnabled: true).allowsTranscription)
    }

    func testLowPowerModeHoldsRecognitionBackEvenDuringAMeditation() {
        XCTAssertFalse(self.makeConditions(
            isAppInForeground: false,
            isAudioSessionActive: true,
            isLowPowerModeEnabled: true
        ).allowsTranscription)
    }

    func testNoRecognitionOnAWarmDevice() {
        XCTAssertFalse(self.makeConditions(thermalState: .serious).allowsTranscription)
        XCTAssertFalse(self.makeConditions(thermalState: .critical).allowsTranscription)
    }

    func testAWarmDeviceHoldsRecognitionBackEvenDuringAMeditation() {
        XCTAssertFalse(self.makeConditions(isAppInForeground: false, isAudioSessionActive: true, thermalState: .serious)
            .allowsTranscription)
    }

    // MARK: Private

    private func makeConditions(
        isAppInForeground: Bool = true,
        isAudioSessionActive: Bool = false,
        isLowPowerModeEnabled: Bool = false,
        thermalState: DeviceConditions.ThermalState = .nominal
    ) -> DeviceConditions {
        DeviceConditions(
            isAppInForeground: isAppInForeground,
            isAudioSessionActive: isAudioSessionActive,
            isLowPowerModeEnabled: isLowPowerModeEnabled,
            thermalState: thermalState
        )
    }
}
