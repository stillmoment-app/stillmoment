//
//  InterruptibleDrag.swift
//  Still Moment
//
//  Presentation Layer - A drag that also reports when the system takes the touch away (ios-068).
//

import SwiftUI

extension View {
    /// Follows one finger from touching down. A touch ends with `onEnded` (lifted) or `onInterrupted`
    /// (taken away, e.g. by locking the device), never with both; SwiftUI alone stays silent then.
    ///
    /// Works in whatever order SwiftUI reports a lifted finger. The one assumption left: `onEnded` comes
    /// no later than one pass of the main loop after the gesture state was reset.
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
                        self.end.moved()
                        self.onChanged(value)
                    }
                    .onEnded { value in
                        if self.end.lifted() {
                            self.onEnded(value)
                        }
                    }
            )
            .onChange(of: self.isTouching) { isTouching in
                guard !isTouching, self.end.reset() else {
                    return
                }
                DispatchQueue.main.async {
                    if self.end.settle() {
                        self.onInterrupted()
                    }
                }
            }
    }

    // MARK: Private

    @GestureState private var isTouching = false
    @State private var end = DragEnd()
}
