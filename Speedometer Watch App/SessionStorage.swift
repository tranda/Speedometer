import Foundation

class SessionStorage: ObservableObject {
    @Published var sessions: [Session] = []

    private let maxSessions = 50
    private let fileManager = FileManager.default

    private var sessionsDirectory: URL {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("Sessions", isDirectory: true)
    }

    init() {
        createDirectoryIfNeeded()
        loadAllSessions()
    }

    private func createDirectoryIfNeeded() {
        if !fileManager.fileExists(atPath: sessionsDirectory.path) {
            try? fileManager.createDirectory(at: sessionsDirectory, withIntermediateDirectories: true)
        }
    }

    private func fileURL(for session: Session) -> URL {
        sessionsDirectory.appendingPathComponent("\(session.id.uuidString).json")
    }

    func save(_ session: Session) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        do {
            let data = try encoder.encode(session)
            try data.write(to: fileURL(for: session))
            sessions.insert(session, at: 0)
            enforceSessionLimit()
        } catch {
            print("Failed to save session: \(error)")
        }
    }

    func delete(_ session: Session) {
        try? fileManager.removeItem(at: fileURL(for: session))
        sessions.removeAll { $0.id == session.id }
    }

    private func loadAllSessions() {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        guard let files = try? fileManager.contentsOfDirectory(at: sessionsDirectory, includingPropertiesForKeys: nil) else {
            return
        }

        var loaded: [Session] = []
        for file in files where file.pathExtension == "json" {
            if let data = try? Data(contentsOf: file),
               let session = try? decoder.decode(Session.self, from: data) {
                loaded.append(session)
            }
        }

        sessions = loaded.sorted { $0.startDate > $1.startDate }
    }

    private func enforceSessionLimit() {
        while sessions.count > maxSessions {
            if let oldest = sessions.last {
                delete(oldest)
            }
        }
    }
}
