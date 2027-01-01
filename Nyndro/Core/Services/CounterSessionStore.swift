//
//  CounterSessionStore.swift
//  Nyndro
//
//  Remembers counter sessions that were not saved or discarded yet
//

import Foundation

/// A counter session interrupted before the user decided what to do with it
struct CounterSession: Codable, Equatable {
    let count: Int
    let duration: TimeInterval
}

/// Keeps unfinished sessions outside the practice, so its progress always matches the history
struct CounterSessionStore {
    
    private static let key = "unfinishedCounterSessions"
    
    var defaults: UserDefaults = .standard
    
    func session(for practiceID: UUID) -> CounterSession? {
        sessions[practiceID.uuidString]
    }
    
    /// A session without repetitions is removed, as there is nothing to resume
    func save(_ session: CounterSession, for practiceID: UUID) {
        var sessions = sessions
        sessions[practiceID.uuidString] = session.count > 0 ? session : nil
        write(sessions)
    }
    
    func remove(for practiceID: UUID) {
        var sessions = sessions
        sessions[practiceID.uuidString] = nil
        write(sessions)
    }
    
    func removeAll() {
        defaults.removeObject(forKey: Self.key)
    }
    
    // MARK: - Private Methods
    
    private var sessions: [String: CounterSession] {
        guard let data = defaults.data(forKey: Self.key) else { return [:] }
        return (try? JSONDecoder().decode([String: CounterSession].self, from: data)) ?? [:]
    }
    
    private func write(_ sessions: [String: CounterSession]) {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        defaults.set(data, forKey: Self.key)
    }
}
