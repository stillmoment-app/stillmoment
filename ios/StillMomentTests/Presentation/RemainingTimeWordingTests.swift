//
//  RemainingTimeWordingTests.swift
//  Still Moment
//
//  Wortlaut der Restzeit im Player (ios-068). Geprueft wird je Sprache ueber das
//  passende `.lproj`-Bundle, damit Deutsch und Englisch unabhaengig von der
//  Test-Locale abgedeckt sind.
//

import XCTest
@testable import StillMoment

final class RemainingTimeWordingTests: XCTestCase {
    func testGermanWording() throws {
        XCTAssertEqual(try self.wording(.remaining(.minutes(12)), language: "de"), "noch 12 Minuten")
        XCTAssertEqual(try self.wording(.remaining(.minutes(1)), language: "de"), "noch 1 Minute")
        XCTAssertEqual(try self.wording(.remaining(.seconds(59)), language: "de"), "noch 59 Sekunden")
        XCTAssertEqual(try self.wording(.remaining(.seconds(1)), language: "de"), "noch 1 Sekunde")
        XCTAssertEqual(try self.wording(.finished, language: "de"), "beendet")
    }

    func testEnglishWording() throws {
        XCTAssertEqual(try self.wording(.remaining(.minutes(12)), language: "en"), "12 minutes left")
        XCTAssertEqual(try self.wording(.remaining(.minutes(1)), language: "en"), "1 minute left")
        XCTAssertEqual(try self.wording(.remaining(.seconds(59)), language: "en"), "59 seconds left")
        XCTAssertEqual(try self.wording(.remaining(.seconds(1)), language: "en"), "1 second left")
        XCTAssertEqual(try self.wording(.finished, language: "en"), "finished")
    }

    // MARK: - Helpers

    private func wording(_ state: RemainingLineState, language: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
        return try RemainingTimeWording.text(for: state, bundle: XCTUnwrap(Bundle(path: path)))
    }
}
