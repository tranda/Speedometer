import SwiftUI

struct SettingsView: View {
    @ObservedObject var speedManager: SpeedManager
    @State private var editValue: Double = 0

    var body: some View {
        VStack(spacing: 12) {
            Text("Ring Max Speed")
                .font(.system(size: 12, weight: .semibold))

            Text("\(Int(editValue)) km/h")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.green)

            HStack(spacing: 20) {
                Button(action: {
                    if editValue > 1 {
                        editValue -= 1
                        speedManager.setRingMaxSpeed(editValue)
                    }
                }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.gray)
                }
                .buttonStyle(.plain)

                Button(action: {
                    if editValue < 200 {
                        editValue += 1
                        speedManager.setRingMaxSpeed(editValue)
                    }
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.green)
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
        .padding(.horizontal, 8)
        .onAppear {
            editValue = speedManager.ringMaxSpeed
        }
    }
}
