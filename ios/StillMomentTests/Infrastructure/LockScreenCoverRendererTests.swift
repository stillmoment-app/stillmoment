//
//  LockScreenCoverRendererTests.swift
//  Still Moment
//
//  Schneidet das Cover genau den beschriebenen Teil aus dem Bild? (ios-069)
//  Geprueft an einem kuenstlichen Bild, in dem jeder Pixel eine eigene Farbe hat, und am Raumbild.
//

import SwiftUI
import UIKit
import XCTest
@testable import StillMoment

final class LockScreenCoverRendererTests: XCTestCase {
    // MARK: Internal

    func testCutsExactlyTheDescribedPartOutOfThePicture() throws {
        // Given
        let picture = try self.picture(width: 16, height: 8)

        // When - Spalten 4 bis 7, Zeilen 2 bis 5
        let cover = try XCTUnwrap(LockScreenCoverRenderer.cut(
            CoverCrop(x: 0.25, y: 0.25, width: 0.25, height: 0.5),
            from: picture
        ))

        // Then
        let expected = (2..<6).map { row in (4..<8).map { column in Self.color(column: column, row: row) } }
        XCTAssertEqual(try self.pixels(of: cover), expected)
    }

    func testKeepsEveryPixelOfThePart() throws {
        // Given - Anteile, die nicht auf ganze Pixel fallen
        let picture = try self.picture(width: 20, height: 20)

        // When - 12,2 Pixel breit ab Spalte 1,6 und Zeile 7,8
        let cover = try XCTUnwrap(LockScreenCoverRenderer.cut(
            CoverCrop(x: 0.08, y: 0.39, width: 0.61, height: 0.61),
            from: picture
        ))

        // Then - ganze Pixel des Bildes, nichts vermischt oder skaliert, kein leerer Rand
        let expected = (8..<20).map { row in (2..<14).map { column in Self.color(column: column, row: row) } }
        XCTAssertEqual(try self.pixels(of: cover), expected)
    }

    func testIgnoresTheScaleOfTheSourcePicture() throws {
        // Given - dasselbe Bild, einmal als @3x geladen
        let crop = CoverCrop(x: 0.25, y: 0.25, width: 0.5, height: 0.5)
        let plain = try XCTUnwrap(LockScreenCoverRenderer.cut(crop, from: self.picture(width: 12, height: 12)))
        let retina = try XCTUnwrap(LockScreenCoverRenderer.cut(
            crop,
            from: self.picture(width: 12, height: 12, scale: 3)
        ))

        // Then - gleich viele und gleiche Pixel, unabhaengig von Bild und Geraet
        XCTAssertEqual(plain.size, CGSize(width: 6, height: 6))
        XCTAssertEqual(retina.size, plain.size)
        XCTAssertEqual(try self.pixels(of: retina), try self.pixels(of: plain))
    }

    func testCoverStaysInsideThePictureWhenTheDescribedPartReachesBeyondIt() throws {
        // Given
        let picture = try self.picture(width: 16, height: 16)

        // When - beschrieben ist ein Teil links oben bzw. rechts unten ueber den Rand hinaus
        let topLeft = try XCTUnwrap(LockScreenCoverRenderer.cut(
            CoverCrop(x: -0.25, y: -0.25, width: 0.5, height: 0.5),
            from: picture
        ))
        let bottomRight = try XCTUnwrap(LockScreenCoverRenderer.cut(
            CoverCrop(x: 0.75, y: 0.75, width: 0.5, height: 0.5),
            from: picture
        ))

        // Then - gleich gross, bis an den Bildrand geschoben, kein leerer Rand
        let first = (0..<8).map { row in (0..<8).map { column in Self.color(column: column, row: row) } }
        let last = (8..<16).map { row in (8..<16).map { column in Self.color(column: column, row: row) } }
        XCTAssertEqual(try self.pixels(of: topLeft), first)
        XCTAssertEqual(try self.pixels(of: bottomRight), last)
    }

    func testCoverOfTheRoomIsSquareAndSharpInFullScreen() throws {
        for appearance in [ColorScheme.light, .dark] {
            // When
            let cover = try XCTUnwrap(PlayerBackdrop.room.lockScreenCover(for: appearance))
            let image = try XCTUnwrap(LockScreenCoverRenderer.image(for: cover))

            // Then - das fertige Bild, in Pixeln; das breiteste iPhone hat 1320
            let bitmap = try XCTUnwrap(image.cgImage)
            XCTAssertEqual(bitmap.width, bitmap.height)
            XCTAssertGreaterThanOrEqual(bitmap.width, 1200)
            XCTAssertEqual(image.scale, 1)
        }
    }

    // MARK: Private

    private struct Pixel: Equatable {
        let red: UInt8
        let green: UInt8
        let blue: UInt8
    }

    private static func color(column: Int, row: Int) -> Pixel {
        Pixel(red: UInt8(column * 10), green: UInt8(row * 10), blue: 200)
    }

    private func picture(width: Int, height: Int, scale: CGFloat = 1) throws -> UIImage {
        let bytes = (0..<height).flatMap { row in
            (0..<width).flatMap { column -> [UInt8] in
                let color = Self.color(column: column, row: row)
                return [color.red, color.green, color.blue, 255]
            }
        }
        let provider = try XCTUnwrap(CGDataProvider(data: Data(bytes) as CFData))
        let image = try XCTUnwrap(CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: self.colorSpace(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        ))
        return UIImage(cgImage: image, scale: scale, orientation: .up)
    }

    /// Zeilen von oben nach unten
    private func pixels(of image: UIImage) throws -> [[Pixel]] {
        let source = try XCTUnwrap(image.cgImage)
        let context = try XCTUnwrap(CGContext(
            data: nil,
            width: source.width,
            height: source.height,
            bitsPerComponent: 8,
            bytesPerRow: source.width * 4,
            space: self.colorSpace(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        context.draw(source, in: CGRect(x: 0, y: 0, width: source.width, height: source.height))
        let data = try XCTUnwrap(context.data).assumingMemoryBound(to: UInt8.self)
        return (0..<source.height).map { row in
            (0..<source.width).map { column in
                let offset = (row * source.width + column) * 4
                return Pixel(red: data[offset], green: data[offset + 1], blue: data[offset + 2])
            }
        }
    }

    private func colorSpace() throws -> CGColorSpace {
        try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB))
    }
}
