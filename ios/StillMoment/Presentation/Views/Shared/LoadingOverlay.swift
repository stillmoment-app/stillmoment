//
//  LoadingOverlay.swift
//  Still Moment
//
//  Presentation Layer - Covers a screen while it loads
//

import SwiftUI

struct LoadingOverlay: View {
    @Environment(\.themeColors)
    private var theme

    var body: some View {
        ProgressView()
            .scaleEffect(1.5)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(self.theme.textPrimary.opacity(.opacityOverlay))
    }
}
