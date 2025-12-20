import Foundation

struct Session: Identifiable, Codable {
    let id: UUID
    let startDate: Date
    let endDate: Date
    let samples: [SpeedSample]

    init(id: UUID = UUID(), startDate: Date, endDate: Date, samples: [SpeedSample]) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.samples = samples
    }

    var totalDistance: Double {
        samples.last?.distance ?? 0
    }

    var maxSpeed: Double {
        samples.map { $0.speed }.max() ?? 0
    }

    var averageSpeed: Double {
        let speeds = samples.map { $0.speed }.filter { $0 > 0 }
        guard !speeds.isEmpty else { return 0 }
        return speeds.reduce(0, +) / Double(speeds.count)
    }

    var duration: TimeInterval {
        endDate.timeIntervalSince(startDate)
    }

    var durationFormatted: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var dateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: startDate)
    }
}
