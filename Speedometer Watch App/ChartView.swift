import SwiftUI
import Charts

struct ChartView: View {
    @ObservedObject var speedManager: SpeedManager
    @State private var showByDistance = false

    var yAxisDomain: ClosedRange<Double> {
        let speeds = speedManager.speedHistory.map { $0.speed }
        guard !speeds.isEmpty else { return 0...10 }
        let minSpeed = speeds.min() ?? 0
        let maxSpeed = speeds.max() ?? 10
        let padding = max((maxSpeed - minSpeed) * 0.1, 1)
        return max(0, minSpeed - padding)...(maxSpeed + padding)
    }

    var xAxisTimeDomain: ClosedRange<Double> {
        guard let first = speedManager.speedHistory.first,
              let last = speedManager.speedHistory.last else { return 0...10 }
        let maxTime = last.time.timeIntervalSince(first.time)
        return 0...max(maxTime, 1)
    }

    var xAxisDistanceDomain: ClosedRange<Double> {
        guard let last = speedManager.speedHistory.last else { return 0...10 }
        return 0...max(last.distance, 1)
    }

    func elapsedSeconds(for sample: SpeedSample) -> Double {
        guard let first = speedManager.speedHistory.first else { return 0 }
        return sample.time.timeIntervalSince(first.time)
    }

    func formatElapsed(_ seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }

    var body: some View {
        VStack(spacing: 4) {
            // Toggle button
            Button(action: {
                showByDistance.toggle()
            }) {
                Text(showByDistance ? "Distance" : "Time")
                    .font(.system(size: 11, weight: .medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.3))
                    .cornerRadius(4)
            }
            .buttonStyle(.plain)

            if speedManager.speedHistory.isEmpty {
                Spacer()
                Text("No data yet")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                Spacer()
            } else {
                Chart(speedManager.speedHistory) { sample in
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

            Spacer().frame(height: 6)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 2) {
                        Text("10s")
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f", speedManager.avg10s))
                            .font(.system(size: 11, weight: .semibold))
                    }
                    HStack(spacing: 2) {
                        Text("1m")
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f", speedManager.avg1min))
                            .font(.system(size: 11, weight: .semibold))
                    }
                    HStack(spacing: 2) {
                        Text("AVG")
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f", speedManager.averageSpeed))
                            .font(.system(size: 11, weight: .semibold))
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text("MAX")
                        .font(.system(size: 9))
                        .foregroundColor(.secondary)
                    Text(String(format: "%.1f", speedManager.maxSpeed))
                        .font(.system(size: 13, weight: .semibold))
                }
            }
        }
        .padding(.horizontal, 8)
    }
}
