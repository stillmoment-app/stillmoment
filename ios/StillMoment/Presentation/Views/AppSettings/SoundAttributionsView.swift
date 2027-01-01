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
            VStack(alignment: .leading, spacing: 4) {
                self.bundledMeditationCredit
                self.bundledMeditationLink(
                    title: "app.settings.soundAttributions.bundledMeditation.license",
                    address: "app.settings.soundAttributions.bundledMeditation.license.url",
                    accessibilityLabel: "accessibility.appSettings.soundAttributions.bundledMeditation.license"
                )
                .accessibilityIdentifier("soundAttributions.bundledMeditation.license")
                self.bundledMeditationLink(
                    title: "app.settings.soundAttributions.bundledMeditation.source",
                    address: "app.settings.soundAttributions.bundledMeditation.source.url",
                    accessibilityLabel: "accessibility.appSettings.soundAttributions.bundledMeditation.source"
                )
                .accessibilityIdentifier("soundAttributions.bundledMeditation.source")
            }
            .cardRowBackground()
        } header: {
            Text("app.settings.soundAttributions.bundledMeditation.header", bundle: .main)
                .textStyle(.section, color: \.sectionHeading)
                .textCase(nil)
        }
    }

    private var bundledMeditationCredit: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(BundledMeditation.recording(appLocalization: Bundle.main.preferredLocalizations.first).title)
                .textStyle(.body, color: \.textPrimary)
            Text("app.settings.soundAttributions.bundledMeditation.author", bundle: .main)
                .textStyle(.caption, color: \.textSecondary)
            Text("app.settings.soundAttributions.bundledMeditation.copyright", bundle: .main)
                .textStyle(.caption, color: \.textSecondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("soundAttributions.bundledMeditation.credit")
    }

    // MARK: - Row Helper

    /// The parameters are localization keys.
    @ViewBuilder
    private func bundledMeditationLink(title: String, address: String, accessibilityLabel: String) -> some View {
        if let url = URL(string: NSLocalizedString(address, comment: "")) {
            Link(destination: url) {
                Text(NSLocalizedString(title, comment: ""))
                    .textStyle(.body, color: \.interactive)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            // Two links share one row: without this style a tap on the row would open both
            .buttonStyle(.borderless)
            .accessibilityLabel(NSLocalizedString(accessibilityLabel, comment: ""))
            .accessibilityHint(
                NSLocalizedString("accessibility.appSettings.soundAttributions.bundledMeditation.hint", comment: "")
            )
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
