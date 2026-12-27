//
//  LockScreenCoverRenderer.swift
//  Still Moment
//
//  Infrastructure - Cuts the lock screen cover out of a picture (ios-069)
//

import UIKit

/// Draws the cover of a guided meditation.
enum LockScreenCoverRenderer {
    // MARK: Internal

    /// - Returns: The finished cover, or nil if the app does not ship the picture.
    static func image(for cover: LockScreenCover) -> UIImage? {
        UIImage(named: cover.imageName).flatMap { self.cut(cover.crop, from: $0) }
    }

    /// Cuts a square out of a picture, pixel by pixel: nothing is scaled, iOS does that itself.
    ///
    /// The result is a bitmap of its own. A view into the source would keep the whole picture in
    /// memory for as long as the meditation runs.
    static func cut(_ crop: CoverCrop, from picture: UIImage) -> UIImage? {
        let width = picture.size.width * picture.scale
        let height = picture.size.height * picture.scale
        // Both sides describe the same length; rounding must not make them differ or reach outside
        let edge = min((crop.width * width).rounded(), width, height)
        guard edge >= 1 else {
            return nil
        }
        let left = min(max((crop.x * width).rounded(), 0), width - edge)
        let top = min(max((crop.y * height).rounded(), 0), height - edge)

        return UIGraphicsImageRenderer(size: CGSize(width: edge, height: edge), format: self.format)
            .image { _ in
                picture.draw(in: CGRect(x: -left, y: -top, width: width, height: height))
            }
    }

    // MARK: Private

    /// One point is one pixel, whatever the screen of the device
    private static var format: UIGraphicsImageRendererFormat {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        return format
    }
}
