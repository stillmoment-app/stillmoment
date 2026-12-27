//
//  GuidedMeditationPlayerView+Previews.swift
//  Still Moment
//
//  SwiftUI previews for GuidedMeditationPlayerView (DEBUG only; built on preview doubles / AppDependencies.live()).
//

#if DEBUG
import SwiftUI

private let previewMeditation = GuidedMeditation(
    fileBookmark: Data(),
    fileName: "test.mp3",
    duration: 600,
    teacher: "Jon Kabat-Zinn",
    name: "Body Scan Meditation"
)

private let previewMeditationLongName = GuidedMeditation(
    fileBookmark: Data(),
    fileName: "test.mp3",
    duration: 600,
    teacher: "Dr. Kristin Neff & Dr. Christopher Germer",
    name: "Loving Kindness Meditation for Self-Compassion and Inner Peace"
)

@MainActor
private func previewPlayer(
    _ meditation: GuidedMeditation = previewMeditation,
    colorScheme: ColorScheme,
    backdrop: PlayerBackdrop = .standard
) -> some View {
    let dependencies = AppDependencies.live(storage: .production())
    return NavigationStack {
        GuidedMeditationPlayerView(meditation: meditation, dependencies: dependencies)
    }
    .environment(\.playerBackdrop, backdrop)
    .environment(\.themeColors, .resolve(colorScheme: colorScheme))
    .environmentObject(dependencies.makeFileOpenHandler())
    .preferredColorScheme(colorScheme)
}

@available(iOS 17.0, *)
#Preview("Dark") {
    previewPlayer(colorScheme: .dark)
}

@available(iOS 17.0, *)
#Preview("Light") {
    previewPlayer(colorScheme: .light)
}

@available(iOS 17.0, *)
#Preview("iPhone SE, long name", traits: .fixedLayout(width: 375, height: 667)) {
    previewPlayer(previewMeditationLongName, colorScheme: .dark)
}

@available(iOS 17.0, *)
#Preview("iPhone Pro Max", traits: .fixedLayout(width: 440, height: 956)) {
    previewPlayer(previewMeditationLongName, colorScheme: .light)
}

@available(iOS 17.0, *)
#Preview("Without picture") {
    previewPlayer(colorScheme: .light, backdrop: .plain)
}
#endif
