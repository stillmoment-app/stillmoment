//
//  TimerView+Previews.swift
//  Still Moment
//
//  SwiftUI previews for TimerView (DEBUG only; built on AppDependencies.live()).
//

#if DEBUG
import SwiftUI

@MainActor
private func previewTimer(
    _ state: TimerState,
    colorScheme: ColorScheme = .dark,
    backdrop: TimerBackdrop = .standard,
    soundFailed: Bool = false
) -> some View {
    let viewModel = TimerViewModel.preview(state: state)
    if soundFailed {
        viewModel.errorMessage = NSLocalizedString("error.timerSoundFailed", comment: "")
    }
    return TimerView(viewModel: viewModel)
        .environment(\.timerBackdrop, backdrop)
        .environment(\.themeColors, .resolve(colorScheme: colorScheme))
        .environmentObject(AppDependencies.live(storage: .production()).makeFileOpenHandler())
        .preferredColorScheme(colorScheme)
}

@available(iOS 17.0, *)
#Preview("Idle") {
    previewTimer(.idle)
}

@available(iOS 17.0, *)
#Preview("Idle, iPhone SE", traits: .fixedLayout(width: 375, height: 667)) {
    previewTimer(.idle)
}

@available(iOS 17.0, *)
#Preview("Preparation, dark") {
    previewTimer(.preparation)
}

@available(iOS 17.0, *)
#Preview("Preparation, light") {
    previewTimer(.preparation, colorScheme: .light)
}

@available(iOS 17.0, *)
#Preview("Preparation, iPhone SE", traits: .fixedLayout(width: 375, height: 667)) {
    previewTimer(.preparation)
}

@available(iOS 17.0, *)
#Preview("Running, dark") {
    previewTimer(.running)
}

@available(iOS 17.0, *)
#Preview("Running, light") {
    previewTimer(.running, colorScheme: .light)
}

@available(iOS 17.0, *)
#Preview("Running, iPhone SE", traits: .fixedLayout(width: 375, height: 667)) {
    previewTimer(.running, colorScheme: .light)
}

@available(iOS 17.0, *)
#Preview("Running, iPhone Pro Max", traits: .fixedLayout(width: 440, height: 956)) {
    previewTimer(.running)
}

@available(iOS 17.0, *)
#Preview("Running, without picture") {
    previewTimer(.running, colorScheme: .light, backdrop: .plain)
}

@available(iOS 17.0, *)
#Preview("Running, sound failed") {
    previewTimer(.running, soundFailed: true)
}

@available(iOS 17.0, *)
#Preview("Running, sound failed, several lines") {
    previewTimer(.running, colorScheme: .light, soundFailed: true)
        .environment(\.dynamicTypeSize, .accessibility5)
}

@available(iOS 17.0, *)
#Preview("Completed") {
    previewTimer(.completed)
}
#endif
