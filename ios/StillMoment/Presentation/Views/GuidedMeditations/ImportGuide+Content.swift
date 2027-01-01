//
//  ImportGuide+Content.swift
//  Still Moment
//
//  Presentation Layer - Texts and symbols of the three guides
//

import Foundation

extension ImportGuide {
    // MARK: Internal

    struct Step: Equatable {
        let icon: String
        let titleKey: String
        let bodyKey: String
    }

    var titleKey: String {
        self.key("title")
    }

    var introKey: String {
        self.key("intro")
    }

    var steps: [Step] {
        self.stepIcons.enumerated().map { index, icon in
            Step(
                icon: icon,
                titleKey: self.key("step\(index + 1).title"),
                bodyKey: self.key("step\(index + 1).body")
            )
        }
    }

    /// Quiet hint below the steps, if the guide has one.
    var noteKey: String? {
        self == .podcast ? self.key("note") : nil
    }

    /// Label of the button that leads on: to the source, or to the files on the device.
    var openButtonKey: String {
        switch self {
        case .files: "guided_meditations.guide.openFiles"
        case .website: "guided_meditations.guide.openWebsite"
        case .podcast: "guided_meditations.guide.openPodcast"
        }
    }

    // MARK: Private

    private var stepIcons: [String] {
        switch self {
        case .files: ["folder", "doc.fill", "checkmark.circle"]
        case .website: ["square.and.arrow.up", "flame", "checkmark.circle"]
        case .podcast: ["magnifyingglass", "square.and.arrow.up", "checkmark.circle"]
        }
    }

    private var textGroup: String {
        switch self {
        case .files: "files"
        case .website: "browser"
        case .podcast: "podcasts"
        }
    }

    private func key(_ part: String) -> String {
        "guided_meditations.guide.howto.\(self.textGroup).\(part)"
    }
}
