//
//  ContentView.swift
//  Speedometer Watch App
//
//  Created by Zoran Trandafilovic on 27.6.25..
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var speedManager: SpeedManager

    var body: some View {
        ZStack {
            // Background: Stats
            VStack {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 2) {
                            Text("10s")
                                .font(.system(size: 8))
                                .foregroundColor(.secondary)
                            Text(String(format: "%.0f", speedManager.avg10s))
                                .font(.system(size: 14, weight: .semibold))
                        }
                        HStack(spacing: 2) {
                            Text("1m")
                                .font(.system(size: 8))
                                .foregroundColor(.secondary)
                            Text(String(format: "%.0f", speedManager.avg1min))
                                .font(.system(size: 14, weight: .semibold))
                        }
                        HStack(spacing: 2) {
                            Text("AVG")
                                .font(.system(size: 8))
                                .foregroundColor(.secondary)
                            Text(String(format: "%.0f", speedManager.averageSpeed))
                                .font(.system(size: 14, weight: .semibold))
                        }
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("MAX")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary)
                        Text(String(format: "%.0f", speedManager.maxSpeed))
                            .font(.system(size: 14, weight: .semibold))
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.top, 20)

            // Foreground: Time, Ring, Distance, Button
            VStack(spacing: 2) {
                Text(speedManager.elapsedTimeFormatted)
                    .font(.system(size: 14, weight: .semibold))

                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 8)

                    Circle()
                        .trim(from: 0.0, to: min(speedManager.currentSpeed / speedManager.ringMaxSpeed, 1.0))
                        .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut, value: speedManager.currentSpeed)

                    VStack(spacing: 0) {
                        Text(String(format: "%.0f", speedManager.currentSpeed))
                            .font(.system(size: 40, weight: .bold))
                        Text("km/h")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                }
                .frame(width: 90, height: 90)

                Text(String(format: "%.0f m", speedManager.totalDistance))
                    .font(.system(size: 14, weight: .semibold))

                Button(action: {
                    if speedManager.isTracking {
                        speedManager.stopTracking()
                    } else {
                        speedManager.startTracking()
                    }
                }) {
                    Text(speedManager.isTracking ? "Stop" : "Start")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .padding(.vertical, 10)
                .padding(.horizontal, 20)
                .background(speedManager.isTracking ? Color.red : Color.green)
                .cornerRadius(10)
                .foregroundColor(.white)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink(destination: SettingsView(speedManager: speedManager)) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 12))
                }
            }
        }
    }
}


#Preview {
    ContentView(speedManager: SpeedManager())
}
