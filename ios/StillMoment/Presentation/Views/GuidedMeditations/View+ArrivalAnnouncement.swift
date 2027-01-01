//
//  View+ArrivalAnnouncement.swift
//  Still Moment
//
//  Presentation Layer - Tells VoiceOver that a meditation was added
//

import SwiftUI
import UIKit

extension View {
    /// The spoken counterpart of the highlight.
    func announcesArrival(of meditation: GuidedMeditation?) -> some View {
        self.onChange(of: meditation?.id) { id in
            guard id != nil, let name = meditation?.name else {
                return
            }
            let text = NSAttributedString(
                string: String(
                    format: NSLocalizedString(
                        "accessibility.library.added",
                        comment: "VoiceOver: %@ is the meditation"
                    ),
                    name
                ),
                attributes: [.accessibilitySpeechQueueAnnouncement: true]
            )
            // VoiceOver reads the library first when the editor closes and would cut the text off
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                UIAccessibility.post(notification: .announcement, argument: text)
            }
        }
    }
}
