import SwiftUI

struct AlarmRingingView: View {
    let onDismiss: () -> Void
    let onSnooze: () -> Void
    @Environment(AlarmStore.self) private var store

    @State private var pulseScale: CGFloat = 1.0

    private var alarm: Alarm? { store.ringingAlarm }

    private var timeString: String {
        guard let alarm else { return "" }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: alarm.time)
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.95).ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                Image(systemName: "alarm.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.orange)
                    .scaleEffect(pulseScale)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                            pulseScale = 1.2
                        }
                    }

                Text(timeString)
                    .font(.system(size: 56, weight: .light, design: .default))
                    .foregroundStyle(.white)

                if let alarm {
                    Text(alarm.label)
                        .font(.title3)
                        .foregroundStyle(.secondary)

                    VStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Text(VolumePreset.nearest(to: alarm.volumeLevel).emoji)
                                .font(.title2)
                            Text("\(Int(AudioEngine.shared.currentVolume * 100))%")
                                .font(.title3.bold().monospacedDigit())
                                .foregroundStyle(.orange)
                        }

                        if alarm.fadeInSeconds > 0 {
                            ProgressView(
                                value: AudioEngine.shared.currentVolume,
                                total: alarm.volumeLevel
                            )
                            .tint(.orange)
                            .frame(width: 200)
                        }
                    }
                }

                Spacer()

                VStack(spacing: 16) {
                    Button {
                        onDismiss()
                    } label: {
                        Text("STOP")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.orange)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    if alarm?.snoozeEnabled == true {
                        Button {
                            onSnooze()
                        } label: {
                            HStack {
                                Text("SNOOZE")
                                if let alarm {
                                    Text("\(alarm.snoozeDuration) min")
                                }
                            }
                            .font(.headline)
                            .foregroundStyle(.orange)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.orange.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
            }
        }
    }
}
