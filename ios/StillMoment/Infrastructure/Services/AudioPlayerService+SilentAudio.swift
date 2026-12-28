//
//  AudioPlayerService+SilentAudio.swift
//  Still Moment
//
//  Infrastructure - Silent audio that keeps the app alive during the pre-roll
//

import AVFoundation
import OSLog

extension AudioPlayerService {
    func startSilentBackgroundAudio() throws {
        // Request audio session first
        _ = try self.coordinator.requestAudioSession(for: .guidedMeditation)

        // Get silent sound from repository (DRY: same source as BackgroundSound picker)
        guard let sound = self.soundRepository.getSound(byId: BackgroundSound.silentId) else {
            Logger.audio.error("Silent sound not found in repository")
            throw AudioPlayerError.fileNotAccessible
        }

        // Parse filename to get name and extension
        let (name, ext) = self.parseFilename(sound.filename)
        guard let silentURL = Bundle.main.url(
            forResource: name,
            withExtension: ext,
            subdirectory: "BackgroundAudio"
        ) else {
            Logger.audio.error("Silent audio file not found", metadata: ["filename": sound.filename])
            throw AudioPlayerError.fileNotAccessible
        }

        let silentPlayer: AVAudioPlayer
        do {
            silentPlayer = try self.makeSilentPlayer(silentURL)
        } catch {
            Logger.audio.error("Failed to start silent background audio", error: error)
            throw AudioPlayerError.playbackFailed(reason: error.localizedDescription)
        }
        silentPlayer.numberOfLoops = -1 // Loop indefinitely
        silentPlayer.volume = 0.01 // Nearly silent
        silentPlayer.prepareToPlay()

        // Kept only if it really plays: a player that did not start keeps nothing alive (ADR-004)
        guard silentPlayer.play() else {
            Logger.audio.error("Silent background audio did not start")
            throw AudioPlayerError.playbackFailed(reason: "Silent background audio did not start")
        }
        self.silentBackgroundPlayer = silentPlayer
        Logger.audio.info("Silent background audio started for preparation countdown")
    }

    /// Parses a filename into name and extension components
    /// - Parameter filename: The full filename (e.g., "silence.mp3")
    /// - Returns: Tuple of (name, extension) where extension may be nil
    private func parseFilename(_ filename: String) -> (name: String, ext: String?) {
        let components = filename.components(separatedBy: ".")
        let name = components.first ?? filename
        let ext = components.count > 1 ? components.last : nil
        return (name, ext)
    }

    /// Whether the silent audio of the pre-roll is playing. Used for diagnostics and testing.
    var isSilentBackgroundAudioActive: Bool {
        self.silentBackgroundPlayer?.isPlaying ?? false
    }

    func stopSilentBackgroundAudio() {
        guard self.silentBackgroundPlayer != nil else {
            return
        }

        self.silentBackgroundPlayer?.stop()
        self.silentBackgroundPlayer = nil
        Logger.audio.info("Silent background audio stopped")
    }
}
