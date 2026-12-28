//
//  WaveformWindowView.swift
//  Still Moment
//
//  Presentation Layer — the scrolling "Tonkopf" window of the waveform player (shared-109).
//

import SwiftUI

/// The core of the waveform player: a ±30 s window of the meditation's waveform that scrolls
/// past a resting point of light in the screen center, the present. Past audio (left of center)
/// is drawn in the accent color, upcoming audio (right) in `waveUpcoming`; silence stays visible
/// as a row of small dots. Grabbing the band scrubs — the gesture is handled here, the scrub
/// state lives in the view model.
///
/// Scrolling is driven by a `TimelineView(.animation)` that interpolates between the audio
/// player's 0.5 s position ticks, so the band glides smoothly without a separate frame
/// counter — the real audio position stays the source of truth. The timeline pauses while
/// paused, dragging, backgrounded, or when Reduce Motion is on (then it steps per tick).
struct WaveformWindowView: View {
    // MARK: Internal

    @ObservedObject var viewModel: GuidedMeditationPlayerViewModel

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack {
                TimelineView(.animation(paused: self.isAnimationPaused)) { context in
                    self.waveCanvas(now: self.visualNow(at: context.date))
                }
                self.nowPoint
            }
            // The baseline that stands in for the wave is lower than the window
            .frame(width: width, height: proxy.size.height)
            .contentShape(Rectangle())
            .interruptibleDrag(
                onChanged: { self.scrub(translation: $0.translation.width, width: width) },
                onEnded: { _ in self.viewModel.endScrub() },
                onInterrupted: { self.viewModel.cancelScrub() }
            )
        }
        .onChange(of: self.viewModel.isPlaying) { playing in
            // Anchor the interpolation when playback (re)starts.
            if playing {
                self.reanchor(to: self.viewModel.displayTime)
            }
        }
        .onChange(of: self.viewModel.displayTime) { newValue in
            // Re-anchor only on a *real* jump (seek, scrub end, background recovery).
            // The 0.5 s position ticks arrive with wall-clock jitter; re-anchoring on every
            // one of them would snap the scroll back a few hundredths each tick (stutter).
            // Ignoring sub-threshold differences lets the interpolation run smoothly while
            // still snapping to the audio's true position after a genuine jump.
            guard self.viewModel.isPlaying, !self.viewModel.isDragging else {
                self.reanchor(to: newValue)
                return
            }
            let projected = self.anchorTime + Date().timeIntervalSince(self.anchorDate)
            if abs(projected - newValue) > Self.reanchorThreshold {
                self.reanchor(to: newValue)
            }
        }
        .onChange(of: self.scenePhase) { _ in
            self.reanchor(to: self.viewModel.displayTime)
        }
        .accessibilityHidden(true)
    }

    // MARK: Private

    @Environment(\.themeColors)
    private var theme
    @Environment(\.scenePhase)
    private var scenePhase
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    /// Anchor for interpolating the smooth scroll between discrete position ticks.
    @State private var anchorTime: TimeInterval = 0
    @State private var anchorDate: Date = .init()

    /// Window mechanics (handoff defaults).
    private static let windowSec: TimeInterval = 60 // ±30 s visible
    private static let barStep: CGFloat = 4
    private static let barWidth: CGFloat = 2.0
    private static let maxHalfFactor: CGFloat = 0.40
    private static let minHalfHeight: CGFloat = 1
    private static let edgeFadeWidth: CGFloat = 60
    private static let nowPointDiameter: CGFloat = 8
    private static let nowPointGlowDiameter: CGFloat = 36
    /// Position jump (seconds) above which the smooth scroll re-anchors to the true audio
    /// position. Comfortably larger than one tick interval so jitter never triggers it.
    private static let reanchorThreshold: TimeInterval = 0.75

    private var isAnimationPaused: Bool {
        !self.viewModel.isPlaying
            || self.viewModel.isDragging
            || self.reduceMotion
            || self.scenePhase != .active
    }

    /// The time the window is centered on. While playing we interpolate forward from the
    /// last real tick; otherwise the view model's `displayTime` (drag position or paused
    /// position) is the truth.
    private func visualNow(at date: Date) -> TimeInterval {
        guard self.viewModel.isPlaying, !self.viewModel.isDragging, !self.reduceMotion else {
            return self.viewModel.displayTime
        }
        let interpolated = self.anchorTime + date.timeIntervalSince(self.anchorDate)
        return min(interpolated, self.viewModel.scrubBounds.upperBound)
    }

    /// Resets the interpolation anchor to a known true position.
    private func reanchor(to time: TimeInterval) {
        self.anchorTime = time
        self.anchorDate = Date()
    }

    // MARK: Canvas

    /// Baseline and wave lie on top of each other and cross-fade: a waveform that is only
    /// generated while the player is open (first opening) appears calmly instead of
    /// jumping in. A waveform that is there from the first frame never fades.
    private func waveCanvas(now: TimeInterval) -> some View {
        ZStack {
            // Stands in for the wave until it is there, and when decoding failed (AK-8).
            self.fallbackBaseline
                .opacity(self.showsWave ? 0 : 1)
            Canvas { context, size in
                self.drawBars(in: context, size: size, now: now)
            }
            .opacity(self.showsWave ? 1 : 0)
        }
        .animation(self.reduceMotion ? nil : .easeInOut(duration: 0.4), value: self.showsWave)
    }

    private var showsWave: Bool {
        !self.viewModel.waveformLoadFailed && self.viewModel.waveform != nil
    }

    private var fallbackBaseline: some View {
        Rectangle()
            .fill(self.theme.waveUpcoming)
            .frame(height: 2)
    }

    private func drawBars(in context: GraphicsContext, size: CGSize, now: TimeInterval) {
        guard let samples = viewModel.waveform?.samples, !samples.isEmpty else {
            return
        }
        let duration = self.viewModel.duration > 0 ? self.viewModel.duration : self.viewModel.meditation.duration
        let density = PlayheadWindowGeometry.pxPerSec(windowSec: Self.windowSec, width: size.width)
        guard duration > 0, density > 0 else {
            return
        }
        let secPerSample = duration / TimeInterval(samples.count)

        // Each bar is a fixed sample (fixed time + amplitude) whose x slides with `now`, so
        // the whole wave scrolls as one rigid band — not fixed bars re-sampling their height
        // every frame (which "jellies"). Bars are grouped into fixed global buckets so the
        // on-screen density stays ~constant across file lengths; bucket boundaries are global
        // multiples of `step`, so which bars are drawn never shifts while scrolling.
        let pxPerSample = CGFloat(secPerSample) * density
        let step = max(1, Int((Self.barStep / max(pxPerSample, 0.0001)).rounded(.up)))
        let halfWindowSamples = Int((Self.windowSec / 2 / secPerSample).rounded(.up)) + step
        let centerIndex = Int(now / secPerSample)
        let firstIndex = max(centerIndex - halfWindowSamples, 0)
        let lastIndex = min(centerIndex + halfWindowSamples, samples.count - 1)
        guard firstIndex <= lastIndex else {
            return
        }

        let metrics = BarMetrics(
            now: now,
            center: size.width / 2,
            density: density,
            cy: size.height / 2,
            maxHalf: size.height * Self.maxHalfFactor,
            bounds: self.viewModel.scrubBounds,
            width: size.width,
            secPerSample: secPerSample
        )
        for bucketStart in stride(from: firstIndex - (firstIndex % step), through: lastIndex, by: step) {
            self.drawBar(in: context, bucketStart: bucketStart, samples: samples, step: step, metrics: metrics)
        }
    }

    /// Draws one bar for the fixed bucket starting at `bucketStart`. Past bars (left of the
    /// now-point) carry the accent, upcoming bars are quieter; both fade out at the edges.
    private func drawBar(
        in context: GraphicsContext,
        bucketStart: Int,
        samples: [Float],
        step: Int,
        metrics: BarMetrics
    ) {
        let sampleTime = TimeInterval(bucketStart) * metrics.secPerSample
        // Outside the playable (trimmed) range → no bar.
        guard sampleTime >= metrics.bounds.lowerBound, sampleTime <= metrics.bounds.upperBound else {
            return
        }
        let positionX = metrics.center + CGFloat(sampleTime - metrics.now) * metrics.density
        let amp = self.peakAmplitude(in: samples, from: bucketStart, step: step)
        let half = max(Self.minHalfHeight, amp * metrics.maxHalf)
        let isPast = sampleTime <= metrics.now
        let fade = self.edgeFade(at: positionX, width: metrics.width)
        guard fade > 0 else {
            return
        }
        let color = isPast ? self.theme.backdropAccent : self.theme.waveUpcoming
        let rect = CGRect(
            x: positionX - Self.barWidth / 2,
            y: metrics.cy - half,
            width: Self.barWidth,
            height: half * 2
        )
        context.fill(Path(roundedRect: rect, cornerRadius: Self.barWidth / 2), with: .color(color.opacity(fade)))
    }

    /// Loudest sample in the fixed bucket `[start, start+step)` — keeps short peaks visible
    /// when several samples collapse into one bar.
    private func peakAmplitude(in samples: [Float], from start: Int, step: Int) -> CGFloat {
        let end = min(start + step, samples.count)
        var peak: Float = 0
        for index in start..<end where samples[index] > peak {
            peak = samples[index]
        }
        return CGFloat(peak)
    }

    /// Linear alpha ramp toward 0 within `edgeFadeWidth` of either edge — the wave dissolves
    /// instead of cutting off hard.
    private func edgeFade(at positionX: CGFloat, width: CGFloat) -> CGFloat {
        let leftFade = min(positionX / Self.edgeFadeWidth, 1)
        let rightFade = min((width - positionX) / Self.edgeFadeWidth, 1)
        return max(0, min(leftFade, rightFade))
    }

    // MARK: Now point

    /// Marks the present in the middle of the window. It rests — only the wave moves.
    private var nowPoint: some View {
        Circle()
            .fill(self.theme.nowPoint)
            .frame(width: Self.nowPointDiameter, height: Self.nowPointDiameter)
            .background(
                RadialGradient(
                    colors: [self.theme.nowPointGlow, self.theme.nowPointGlow.opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: Self.nowPointGlowDiameter / 2
                )
                .frame(width: Self.nowPointGlowDiameter, height: Self.nowPointGlowDiameter)
            )
    }

    // MARK: Scrub

    private func scrub(translation: CGFloat, width: CGFloat) {
        if !self.viewModel.isDragging {
            self.viewModel.beginScrub()
        }
        let newNow = PlayheadWindowGeometry.draggedNow(
            startNow: self.viewModel.dragStartTime,
            translation: translation,
            windowSec: Self.windowSec,
            width: width,
            bounds: self.viewModel.scrubBounds
        )
        self.viewModel.scrub(to: newNow)
    }
}

// MARK: - BarMetrics

/// Per-frame render constants shared by every bar of one `drawBars` pass.
private struct BarMetrics {
    let now: TimeInterval
    let center: CGFloat
    let density: CGFloat
    let cy: CGFloat
    let maxHalf: CGFloat
    let bounds: ClosedRange<TimeInterval>
    let width: CGFloat
    let secPerSample: TimeInterval
}
