import Foundation
import CoreLocation
import Combine

struct SpeedSample: Identifiable, Codable {
    let id: UUID
    let time: Date
    let speed: Double
    let distance: Double

    init(id: UUID = UUID(), time: Date, speed: Double, distance: Double) {
        self.id = id
        self.time = time
        self.speed = speed
        self.distance = distance
    }
}

class SpeedManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private var locationManager = CLLocationManager()
    private var lastLocation: CLLocation?
    private var sessionStart: Date = Date()

    weak var sessionStorage: SessionStorage?

    @Published var currentSpeed: Double = 0.0
    @Published var averageSpeed: Double = 0.0
    @Published var maxSpeed: Double = 0.0
    @Published var totalDistance: Double = 0.0
    @Published var isTracking: Bool = false
    @Published var speedHistory: [SpeedSample] = []

    @Published var ringMaxSpeed: Double = UserDefaults.standard.double(forKey: "RingMaxSpeed") == 0 ? 100 : UserDefaults.standard.double(forKey: "RingMaxSpeed")

    var avg10s: Double {
        let cutoff = Date().addingTimeInterval(-10)
        let recent = speedHistory.filter { $0.time >= cutoff && $0.speed > 0 }
        guard !recent.isEmpty else { return 0 }
        return recent.map { $0.speed }.reduce(0, +) / Double(recent.count)
    }

    var avg1min: Double {
        let cutoff = Date().addingTimeInterval(-60)
        let recent = speedHistory.filter { $0.time >= cutoff && $0.speed > 0 }
        guard !recent.isEmpty else { return 0 }
        return recent.map { $0.speed }.reduce(0, +) / Double(recent.count)
    }

    var elapsedTime: TimeInterval {
        guard isTracking || !speedHistory.isEmpty else { return 0 }
        return Date().timeIntervalSince(sessionStart)
    }

    var elapsedTimeFormatted: String {
        let time = elapsedTime
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.activityType = .fitness
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        requestPermissionIfNeeded()
    }

    func requestPermissionIfNeeded() {
        if locationManager.authorizationStatus == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        }
    }

    func startTracking() {
        resetStats()
        sessionStart = Date()

        let status = locationManager.authorizationStatus
        if status == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        } else if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.startUpdatingLocation()
        }
        isTracking = true
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if isTracking && (manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways) {
            locationManager.startUpdatingLocation()
        }
    }

    func stopTracking() {
        locationManager.stopUpdatingLocation()
        isTracking = false
        saveCurrentSession()
    }

    private func saveCurrentSession() {
        guard totalDistance >= 10, !speedHistory.isEmpty else { return }

        let session = Session(
            startDate: sessionStart,
            endDate: Date(),
            samples: speedHistory
        )
        sessionStorage?.save(session)
    }

    private func resetStats() {
        speedHistory = []
        totalDistance = 0
        averageSpeed = 0
        maxSpeed = 0
        currentSpeed = 0
        lastLocation = nil
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isTracking, let newLocation = locations.last else { return }

        let speedMS = max(0, newLocation.speed)
        let speedKPH = speedMS * 3.6
        currentSpeed = speedKPH

        if let last = lastLocation {
            let distance = newLocation.distance(from: last)
            if distance > 0 {
                totalDistance += distance
            }
        }

        lastLocation = newLocation

        let sample = SpeedSample(time: Date(), speed: speedKPH, distance: totalDistance)
        speedHistory.append(sample)

        if speedKPH > 0 {
            let speeds = speedHistory.map { $0.speed }.filter { $0 > 0 }
            averageSpeed = speeds.reduce(0, +) / Double(speeds.count)
            maxSpeed = max(maxSpeed, speedKPH)
        }
    }

    func setRingMaxSpeed(_ value: Double) {
        ringMaxSpeed = value
        UserDefaults.standard.set(value, forKey: "RingMaxSpeed")
    }
}
