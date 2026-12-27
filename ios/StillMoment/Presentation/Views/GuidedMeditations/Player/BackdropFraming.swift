//
//  BackdropFraming.swift
//  Still Moment
//
//  Presentation Layer - Places a backdrop picture on the screen (ios-068).
//

import SwiftUI

/// Decides which part of a backdrop picture the screen shows.
///
/// The picture always fills the screen. Where it has to be cropped, the visible window stays as
/// close to the picture's center as possible while keeping the essential part in full view.
/// All positions along an axis are fractions of the picture's extent (0…1).
enum BackdropFraming {
    /// Places the picture on the screen.
    ///
    /// - Parameter screen: Size of the **whole** screen area — see `screen(content:safeArea:)`.
    static func placement(of picture: BackdropPicture, on screen: CGSize) -> BackdropPlacement {
        guard screen.width > 0, screen.height > 0 else {
            return BackdropPlacement(pictureRect: .zero)
        }

        let size = CGSize(
            width: max(screen.width, screen.height * picture.aspectRatio),
            height: max(screen.height, screen.width / picture.aspectRatio)
        )
        let startX = self.windowStart(
            visible: screen.width / size.width,
            essential: picture.essentialWidth,
            accessories: picture.accessories
        )
        let startY = self.windowStart(visible: screen.height / size.height, essential: picture.essentialHeight)

        return BackdropPlacement(pictureRect: CGRect(
            x: -startX * size.width,
            y: -startY * size.height,
            width: size.width,
            height: size.height
        ))
    }

    /// The whole screen area behind the content, including the safe area.
    ///
    /// The safe area changes when the tab bar fades out, the whole area does not — so neither the
    /// picture nor the floor edge jumps.
    static func screen(content: CGSize, safeArea: EdgeInsets) -> CGSize {
        CGSize(
            width: content.width + safeArea.leading + safeArea.trailing,
            height: content.height + safeArea.top + safeArea.bottom
        )
    }

    /// Screen position at which the wall meets the floor.
    static func floorEdge(of backdrop: PlayerBackdrop, on screen: CGSize) -> CGFloat {
        guard let picture = backdrop.picture else {
            return screen.height * backdrop.floorEdge
        }
        return self.placement(of: picture, on: screen).y(atPictureHeight: backdrop.floorEdge)
    }

    /// Start of the visible window along one axis, as close to the picture's center as possible.
    /// The rule itself is `PictureWindow`.
    static func windowStart(
        visible: CGFloat,
        essential: ClosedRange<CGFloat>,
        accessories: [ClosedRange<CGFloat>] = []
    ) -> CGFloat {
        PictureWindow.start(visible: visible, essential: essential, accessories: accessories)
    }
}

/// Where a backdrop picture lies on the screen, in screen coordinates.
struct BackdropPlacement: Equatable {
    /// Covers the whole screen and usually reaches beyond it.
    let pictureRect: CGRect

    /// Screen position of a height in the picture (0 = top edge, 1 = bottom edge).
    func y(atPictureHeight fraction: CGFloat) -> CGFloat {
        self.pictureRect.minY + fraction * self.pictureRect.height
    }
}
