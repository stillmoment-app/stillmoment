//
//  ProgressLineTouch.swift
//  Still Moment
//
//  Presentation Layer - What a touch on the progress line means: tap or drag (ios-068).
//

import CoreGraphics

/// One finger on the progress line, from touching down to lifting off.
///
/// Touching down alone does nothing. A tap counts when the finger lifts inside the touch area.
/// Once the finger has moved sideways it is a drag: the pearl follows, and lifting off anywhere
/// ends it. A touch the system takes away changes nothing.
struct ProgressLineTouch {
    // MARK: Lifecycle

    init(lineWidth: CGFloat, area: CGSize) {
        self.lineWidth = lineWidth
        self.area = area
    }

    // MARK: Internal

    enum Action: Equatable {
        /// A tap: jump to this share of the line.
        case jump(Double)
        /// The finger drags the pearl to this share. The share may lie outside 0…1.
        case drag(Double)
        /// The dragging finger lifted: the pearl stays where it is.
        case drop
        /// The drag was interrupted: back to where it started.
        case cancel
    }

    let lineWidth: CGFloat
    /// Size of the touch area; the line is centered in it.
    let area: CGSize

    /// `sideways` is the distance from where the finger touched down.
    mutating func moved(to x: CGFloat, sideways: CGFloat) -> Action? {
        if abs(sideways) >= Self.dragThreshold {
            self.isDragging = true
        }
        return self.isDragging ? .drag(self.share(at: x)) : nil
    }

    mutating func lifted(at point: CGPoint) -> Action? {
        if self.isDragging {
            self.isDragging = false
            return .drop
        }
        guard CGRect(origin: .zero, size: self.area).contains(point) else {
            return nil
        }
        return .jump(self.share(at: point.x))
    }

    mutating func interrupted() -> Action? {
        guard self.isDragging else {
            return nil
        }
        self.isDragging = false
        return .cancel
    }

    // MARK: Private

    /// Far enough that a slightly trembling tap stays a tap
    private static let dragThreshold: CGFloat = 8

    private var isDragging = false

    private func share(at x: CGFloat) -> Double {
        Double((x - (self.area.width - self.lineWidth) / 2) / self.lineWidth)
    }
}
