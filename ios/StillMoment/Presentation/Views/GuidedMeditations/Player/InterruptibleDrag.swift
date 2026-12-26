//
//  InterruptibleDrag.swift
//  Still Moment
//
//  Presentation Layer - A drag that also reports when the system takes the touch away (ios-068).
//

import SwiftUI

extension View {
    /// Follows one finger from touching down. Every touch ends with exactly one of `onEnded` (lifted)
    /// or `onInterrupted` (taken away, e.g. by a system gesture); SwiftUI alone stays silent then.
    func interruptibleDrag(
        onChanged: @escaping (DragGesture.Value) -> Void,
        onEnded: @escaping (DragGesture.Value) -> Void,
        onInterrupted: @escaping () -> Void
    ) -> some View {
        self.modifier(InterruptibleDrag(onChanged: onChanged, onEnded: onEnded, onInterrupted: onInterrupted))
    }
}

private struct InterruptibleDrag: ViewModifier {
    // MARK: Internal

    let onChanged: (DragGesture.Value) -> Void
    let onEnded: (DragGesture.Value) -> Void
    let onInterrupted: () -> Void

    func body(content: Content) -> some View {
        content
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating(self.$isTouching) { _, isTouching, _ in
                        isTouching = true
                    }
                    .onChanged { value in
                        self.awaitsEnd = true
                        self.onChanged(value)
                    }
                    .onEnded { value in
                        self.awaitsEnd = false
                        self.onEnded(value)
                    }
            )
            .onChange(of: self.isTouching) { isTouching in
                // SwiftUI resets the gesture state in both cases; a lifted finger has ended before
                guard !isTouching, self.awaitsEnd else {
                    return
                }
                self.awaitsEnd = false
                self.onInterrupted()
            }
    }

    // MARK: Private

    @GestureState private var isTouching = false
    @State private var awaitsEnd = false
}
