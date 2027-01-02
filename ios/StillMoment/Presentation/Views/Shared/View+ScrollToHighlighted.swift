//
//  View+ScrollToHighlighted.swift
//  Still Moment
//
//  Presentation Layer - Brings a newly added meditation into view
//

import SwiftUI

extension View {
    /// Scrolls a list just far enough to show the highlighted row, without an animation.
    func scrollsToHighlighted(_ id: UUID?) -> some View {
        ScrollViewReader { proxy in
            self.onChange(of: id) { newValue in
                if let newValue {
                    proxy.scrollTo(newValue)
                }
            }
        }
    }
}
