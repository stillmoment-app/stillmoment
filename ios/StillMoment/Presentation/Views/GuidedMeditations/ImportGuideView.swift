//
//  ImportGuideView.swift
//  Still Moment
//
//  Presentation Layer - How a recording gets into the library, in three steps
//

import SwiftUI

/// Shows one of the three guides. With a source, a button opens it outside the app; the guide
/// for files opens the file picker. The other texts are the same in every case.
struct ImportGuideView: View {
    // MARK: Lifecycle

    /// - Parameter isImporting: A picked file is being read
    init(guide: ImportGuide, isImporting: Bool = false, onPickFile: @escaping (URL) -> Void) {
        self.guide = guide
        self.source = nil
        self.isImporting = isImporting
        self.onOpenSource = {}
        self.onPickFile = onPickFile
    }

    /// The guide for a recommended source
    init(source: MeditationSource, onOpenSource: @escaping () -> Void) {
        self.guide = source.guide
        self.source = source
        self.isImporting = false
        self.onOpenSource = onOpenSource
        self.onPickFile = { _ in }
    }

    // MARK: Internal

    var body: some View {
        ZStack {
            self.theme.backgroundGradient
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    self.header
                    self.intro
                    self.steps
                    self.note
                    self.openButton
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
            }
            .screenScrollEdges()

            if self.isImporting {
                LoadingOverlay()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: self.$showingFilePicker) {
            DocumentPicker(onPick: self.onPickFile)
        }
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme

    @State private var showingFilePicker = false

    private let guide: ImportGuide
    private let source: MeditationSource?
    private let isImporting: Bool
    private let onOpenSource: () -> Void
    private let onPickFile: (URL) -> Void

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("guided_meditations.guide.howto.eyebrow")
                .textStyle(.micro, color: \.interactive)
                .textCase(.uppercase)
                .tracking(1.6)
                .accessibilityHidden(true)
            Text(LocalizedStringKey(self.guide.titleKey))
                .textStyle(.screenTitle, color: \.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("library.guide.\(self.guide.rawValue).title")
        }
        .padding(.bottom, 12)
    }

    private var intro: some View {
        Text(LocalizedStringKey(self.guide.introKey))
            .textStyle(.caption, color: \.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 20)
    }

    private var steps: some View {
        VStack(spacing: 0) {
            ForEach(Array(self.guide.steps.enumerated()), id: \.element.titleKey) { index, step in
                if index > 0 {
                    HowToImportStepConnector()
                }
                HowToImportStepCard(
                    stepNumber: index + 1,
                    icon: step.icon,
                    titleKey: step.titleKey,
                    bodyKey: step.bodyKey
                )
            }
        }
    }

    /// Quiet hint below the steps, read by VoiceOver right after step 3.
    @ViewBuilder private var note: some View {
        if let noteKey = self.guide.noteKey {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "info.circle")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(self.theme.textSecondary)
                    .accessibilityHidden(true)
                Text(LocalizedStringKey(noteKey))
                    .textStyle(.caption, color: \.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 4)
            .padding(.top, 16)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("library.guide.podcast.note")
        }
    }

    @ViewBuilder private var openButton: some View {
        if let source = self.source {
            VStack(spacing: 10) {
                self.button(action: self.onOpenSource)
                    .accessibilityHint("guided_meditations.guide.openSource")
                Text(source.host)
                    .textStyle(.micro, color: \.textSecondary)
                    .accessibilityIdentifier("library.guide.address")
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 28)
        } else if self.guide == .files {
            self.button { self.showingFilePicker = true }
                .frame(maxWidth: .infinity)
                .padding(.top, 28)
        }
    }

    private func button(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(LocalizedStringKey(self.guide.openButtonKey))
                .multilineTextAlignment(.center)
        }
        .warmPrimaryButton()
        .disabled(self.isImporting)
        .accessibilityIdentifier("library.guide.open")
    }
}

// MARK: - Previews

#if DEBUG
@available(iOS 17.0, *)
#Preview("Guides") {
    ThemeRootView {
        TabView {
            ForEach(ImportGuide.allCases, id: \.self) { guide in
                NavigationStack {
                    ImportGuideView(guide: guide) { _ in }
                }
            }
        }
        .tabViewStyle(.page)
    }
}
#endif
