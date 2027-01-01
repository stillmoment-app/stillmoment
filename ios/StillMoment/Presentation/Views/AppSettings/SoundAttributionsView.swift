//
//  SoundAttributionsView.swift
//  Still Moment
//
//  Presentation Layer - Static sound attribution credits screen
//

import SwiftUI

/// Static screen listing the source of all sounds used in the app.
///
/// Gongs, interval and background sounds are from Pixabay (Pixabay Content License):
/// attribution is not legally required, but shown as voluntary transparency.
/// The bundled meditation is under CC BY-NC-ND 4.0, which requires naming author, copyright
/// and license; it is named whether or not it is still in the library (shared-151).
/// Sources: `dev-docs/reference/audio-sources.md`
struct SoundAttributionsView: View {
    @Environment(\.themeColors)
    private var theme

    /// The recording in the language the app shows now
    private let bundledMeditation = BundledMeditation.recording(
        appLocalization: Bundle.main.preferredLocalizations.first
    )

    var body: some View {
        ZStack {
            self.theme.backgroundGradient
                .ignoresSafeArea()

            Form {
                self.gongSoundsSection
                self.intervalSoundsSection
                self.backgroundSoundsSection
                self.bundledMeditationSection
            }
            .screenScrollEdges()
            .scrollContentBackground(.hidden)
            .screenTitleBar("app.settings.soundAttributions.page.title")
        }
    }

    // MARK: - Sections

    private var gongSoundsSection: some View {
        Section {
            self.soundRow(
                name: NSLocalizedString("gong.temple-bell", comment: ""),
                url: URL(string: "https://pixabay.com/sound-effects/tibetan-singing-bowl-55786/")
            )
            self.soundRow(
                name: NSLocalizedString("gong.classic-bowl", comment: ""),
                url: URL(string: "https://pixabay.com/sound-effects/film-special-effects-singing-bowl-hit-3-33366/")
            )
            self.soundRow(
                name: NSLocalizedString("gong.deep-resonance", comment: ""),
                url: URL(string: "https://pixabay.com/sound-effects/singing-bowl-male-frequency-29714/")
            )
            self.soundRow(
                name: NSLocalizedString("gong.clear-strike", comment: ""),
                url: URL(string: "https://pixabay.com/sound-effects/singing-bowl-strike-sound-84682/")
            )
        } header: {
            Text("app.settings.soundAttributions.gongs.header", bundle: .main)
                .textStyle(.section, color: \.sectionHeading)
                .textCase(nil)
        }
    }

    private var intervalSoundsSection: some View {
        Section {
            self.soundRow(
                name: NSLocalizedString("gong.soft-interval", comment: ""),
                url: URL(string: "https://pixabay.com/sound-effects/triangle-40209/")
            )
        } header: {
            Text("app.settings.soundAttributions.interval.header", bundle: .main)
                .textStyle(.section, color: \.sectionHeading)
                .textCase(nil)
        }
    }

    private var backgroundSoundsSection: some View {
        Section {
            self.soundRow(
                name: NSLocalizedString("app.settings.soundAttributions.forest.name", comment: ""),
                url: URL(string: "https://pixabay.com/sound-effects/nature-forest-ambience-296528/")
            )
            self.soundRow(
                name: NSLocalizedString("app.settings.soundAttributions.cozyRain.name", comment: ""),
                url: URL(string: "https://pixabay.com/sound-effects/dragon-studio-cozy-midnight-rain-02-448573/")
            )
        } header: {
            Text("app.settings.soundAttributions.background.header", bundle: .main)
                .textStyle(.section, color: \.sectionHeading)
                .textCase(nil)
        }
    }

    private var bundledMeditationSection: some View {
        Section {
            self.bundledMeditationCredit
            self.linkRow(
                "app.settings.soundAttributions.bundledMeditation.license",
                url: self.bundledMeditation.licenseURL,
                identifier: "soundAttributions.bundledMeditation.license"
            )
            self.linkRow(
                "app.settings.soundAttributions.bundledMeditation.source",
                url: self.bundledMeditation.sourceURL,
                identifier: "soundAttributions.bundledMeditation.source"
            )
        } header: {
            Text("app.settings.soundAttributions.bundledMeditation.header", bundle: .main)
                .textStyle(.section, color: \.sectionHeading)
                .textCase(nil)
        }
    }

    private var bundledMeditationCredit: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: self.bundledMeditation.title)
                .textStyle(.body, color: \.textPrimary)
            Text(verbatim: self.bundledMeditation.teacher)
                .textStyle(.caption, color: \.textSecondary)
            Text("app.settings.soundAttributions.bundledMeditation.copyright", bundle: .main)
                .textStyle(.caption, color: \.textSecondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("soundAttributions.bundledMeditation.credit")
        .cardRowBackground()
    }

    // MARK: - Row Helper

    @ViewBuilder
    private func linkRow(_ title: LocalizedStringKey, url: URL?, identifier: String) -> some View {
        if let url {
            Link(destination: url) {
                Text(title, bundle: .main)
                    .textStyle(.body, color: \.interactive)
            }
            .accessibilityIdentifier(identifier)
            .accessibilityHint(
                NSLocalizedString("accessibility.appSettings.soundAttributions.bundledMeditation.hint", comment: "")
            )
            .cardRowBackground()
        }
    }

    private func soundRow(name: String, url: URL?) -> some View {
        HStack {
            Text(name)
                .textStyle(.body, color: \.textPrimary)
            if let url {
                Spacer()
                Link(NSLocalizedString("app.settings.soundAttributions.source", comment: ""), destination: url)
                    .textStyle(.body, color: \.interactive)
            }
        }
        .cardRowBackground()
    }
}

// MARK: - Preview

@available(iOS 17.0, *)
#Preview {
    NavigationStack {
        SoundAttributionsView()
    }
}
