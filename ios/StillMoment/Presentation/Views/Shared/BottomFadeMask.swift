//
//  BottomFadeMask.swift
//  Still Moment
//
//  Presentation Layer - Luft unter der letzten Zeile der Bibliothekslisten.
//

import SwiftUI

enum BottomFadeMask {
    /// Luft unter der letzten Zeile — spiegelt `contentPadding(bottom = 80.dp)` auf Android.
    static let contentInset: CGFloat = 80
}

extension View {
    /// Luft unter der letzten Zeile, damit sie beim Scrollen ans Ende frei ueber der
    /// Tab-Leiste steht.
    func bottomFadeContentInset() -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: BottomFadeMask.contentInset)
        }
    }
}
