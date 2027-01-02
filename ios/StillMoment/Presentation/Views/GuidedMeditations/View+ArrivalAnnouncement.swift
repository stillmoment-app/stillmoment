//
//  View+ArrivalAnnouncement.swift
//  Still Moment
//
//  Presentation Layer - Tells VoiceOver that a meditation was added
//

import SwiftUI
import UIKit

extension View {
    /// Posts what the library says about each arrival.
    func announces(_ arrival: GuidedMeditationsListViewModel.Arrival?) -> some View {
        // Only the value handed to the closure is the new one; `arrival` would still be the old
        self.onChange(of: arrival) { newArrival in
            guard let newArrival else {
                return
            }
            let text = NSAttributedString(
                string: newArrival.announcement,
                attributes: [.accessibilitySpeechQueueAnnouncement: true]
            )
            // VoiceOver reads the library first when the editor closes and would cut the text off
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                UIAccessibility.post(notification: .announcement, argument: text)
            }
        }
    }
}
