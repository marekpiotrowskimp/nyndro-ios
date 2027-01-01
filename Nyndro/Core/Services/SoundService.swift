//
//  SoundService.swift
//  Nyndro
//
//  Service for playing audio feedback
//

import AVFoundation

/// Service responsible for playing sound effects
final class SoundService: ObservableObject {
    
    // MARK: - Singleton
    
    static let shared = SoundService()
    
    // MARK: - Properties
    
    private var audioPlayer: AVAudioPlayer?
    private var soundCache: [String: URL] = [:]
    
    // MARK: - Initialization
    
    private init() {
        setupAudioSession()
        preloadSounds()
    }
    
    // MARK: - Setup
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    private func preloadSounds() {
        let soundNames = ["click", "bell", "singing_bowl", "gong"]
        
        for name in soundNames {
            // Try to find in Sounds subdirectory first, then in main bundle
            if let url = Bundle.main.url(forResource: name, withExtension: "mp3", subdirectory: "Sounds") {
                soundCache[name] = url
            } else if let url = Bundle.main.url(forResource: name, withExtension: "wav", subdirectory: "Sounds") {
                soundCache[name] = url
            } else if let url = Bundle.main.url(forResource: name, withExtension: "mp3") {
                soundCache[name] = url
            } else if let url = Bundle.main.url(forResource: name, withExtension: "wav") {
                soundCache[name] = url
            }
        }
    }
    
    // MARK: - Playback
    
    /// Play sound for counter sound type
    func play(sound: CounterSound) {
        guard sound != .none,
              let fileName = sound.fileName,
              let url = soundCache[fileName] else {
            return
        }
        
        playSound(at: url)
    }
    
    /// Play sound from URL
    private func playSound(at url: URL) {
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            print("Failed to play sound: \(error)")
        }
    }
}
