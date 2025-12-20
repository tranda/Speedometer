import SwiftUI
import Charts

struct SessionDetailView: View {
    let session: Session
    @State private var showByDistance = false

    var yAxisDomain: ClosedRange<Double> {
        let speeds = session.samples.map { $0.speed }
        guard !speeds.isEmpty else { return 0...10 }
        let minSpeed = speeds.min() ?? 0
        let maxSpeed = speeds.max() ?? 10
        let padding = max((maxSpeed - minSpeed) * 0.1, 1)
        return max(0, minSpeed - padding)...(maxSpeed + padding)
    }

    var xAxisTimeDomain: ClosedRange<Double> {
        guard let first = session.samples.first,
              let last = session.samples.last else { return 0...10 }
        let maxTime = last.time.timeIntervalSince(first.time)
        return 0...max(maxTime, 1)
    }

    var xAxisDistanceDomain: ClosedRange<Double> {
        guard let last = session.samples.last else { return 0...10 }
        return 0...max(last.distance, 1)
    }

    func elapsedSeconds(for sample: SpeedSample) -> Double {
        guard let first = session.samples.first else { return 0 }
        return sample.time.timeIntervalSince(first.time)
    }

    func formatElapsed(_ seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Text(session.dateFormatted)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)

                HStack(spacing: 12) {
                    StatBox(label: "Time", value: session.durationFormatted)
                    StatBox(label: "Dist", value: String(format: "%.0fm", session.totalDistance))
                }

                HStack(spacing: 12) {
                    StatBox(label: "AVG", value: String(format: "%.1f", session.averageSpeed))
                    StatBox(label: "MAX", value: String(format: "%.1f", session.maxSpeed), highlight: true)
                }

                Button(action: {
                    showByDistance.toggle()
                }) {
                    Text(showByDistance ? "Distance" : "Time")
                        .font(.system(size: 10, weight: .medium))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.3))
                        .cornerRadius(4)
                }
                .buttonStyle(.plain)

                Chart(session.samples) { sample in
                    if showByDistance {
                        LineMark(
                            x: .value("Distance", sample.distance),
                            y: .value("Speed", sample.speed)
                        )
                        .foregroundStyle(Color.green)

                        AreaMark(
                            x: .value("Distance", sample.distance),
                            y: .value("Speed", sample.speed)
                        )
                        .foregroundStyle(Color.green.opacity(0.2))
                    } else {
                        LineMark(
                            x: .value("Time", elapsedSeconds(for: sample)),
                            y: .value("Speed", sample.speed)
                        )
                        .foregroundStyle(Color.green)

                        AreaMark(
                            x: .value("Time", elapsedSeconds(for: sample)),
                            y: .value("Speed", sample.speed)
                        )
                        .foregroundStyle(Color.green.opacity(0.2))
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 3)) { value in
                        AxisValueLabel {
                            if showByDistance {
                                if let dist = value.as(Double.self) {
                                    Text("\(Int(dist))m")
                                        .font(.system(size: 7))
                                }
                            } else {
                                if let seconds = value.as(Double.self) {
                                    Text(formatElapsed(seconds))
                                        .font(.system(size: 7))
                                }
                            }
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                        AxisValueLabel {
                            if let speed = value.as(Double.self) {
                                Text(String(format: "%.1f", speed))
                                    .font(.system(size: 8))
                            }
                        }
                    }
                }
                .chartXScale(domain: showByDistance ? xAxisDistanceDomain : xAxisTimeDomain)
                .chartYScale(domain: yAxisDomain)
                .frame(height: 80)
                .clipped()
            }
            .padding(.horizontal, 8)
        }
    }
}

struct StatBox: View {
    let label: String
    let value: String
    var highlight: Bool = false

    var body: some View {
        VStack(spacing: 1) {
            Text(label)
                .font(.system(size: 8))
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(highlight ? .green : .primary)
        }
        .frame(maxWidth: .infinity)
    }
}
