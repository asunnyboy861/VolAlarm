import SwiftUI

struct AlarmRowView: View {
    let alarm: Alarm
    let onToggle: () -> Void
    let onVolumeChange: ((Float) -> Void)?

    @State private var localVolume: Float = 0.65

    init(alarm: Alarm, onToggle: @escaping () -> Void, onVolumeChange: ((Float) -> Void)? = nil) {
        self.alarm = alarm
        self.onToggle = onToggle
        self.onVolumeChange = onVolumeChange
    }

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: alarm.time)
    }

    private var dayString: String {
        if alarm.repeatDays.isEmpty { return "" }
        let daySymbols = Calendar.current.shortWeekdaySymbols
        return alarm.repeatDays.compactMap { daySymbols[safe: $0 - 1] }.joined(separator: " ")
    }

    private var volumeIcon: String {
        if localVolume < 0.3 { return "speaker.fill" }
        if localVolume < 0.7 { return "speaker.wave.2.fill" }
        return "speaker.wave.3.fill"
    }

    private var volumeColor: Color {
        if localVolume < 0.3 { return .green }
        if localVolume < 0.7 { return .orange }
        return .red
    }

    private var presetEmoji: String {
        VolumePreset.nearest(to: localVolume).emoji
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(timeString)
                        .font(.title2.bold())
                        .foregroundStyle(alarm.isEnabled ? .primary : .secondary)

                    HStack(spacing: 6) {
                        Text(alarm.label)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        if !dayString.isEmpty {
                            Text(dayString)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Spacer()

                VStack(spacing: 4) {
                    HStack(spacing: 4) {
                        Text(presetEmoji)
                            .font(.caption)
                        Image(systemName: volumeIcon)
                            .foregroundStyle(alarm.isEnabled ? volumeColor : .secondary)
                            .font(.caption)
                        Text("\(Int(localVolume * 100))%")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundStyle(alarm.isEnabled ? volumeColor : .secondary)
                    }

                    if alarm.fadeInSeconds > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: "arrow.up.right")
                                .font(.caption2)
                            Text("\(alarm.fadeInSeconds)s fade-in")
                                .font(.caption2)
                        }
                        .foregroundStyle(.secondary)
                    }
                }

                Toggle("", isOn: Binding(
                    get: { alarm.isEnabled },
                    set: { _ in onToggle() }
                ))
                .labelsHidden()
            }

            if alarm.isEnabled {
                HStack(spacing: 8) {
                    Image(systemName: "speaker.fill")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Slider(
                        value: $localVolume,
                        in: 0.05...1.0,
                        step: 0.05
                    ) {
                        Text("Volume")
                    } onEditingChanged: { editing in
                        if !editing {
                            onVolumeChange?(localVolume)
                        }
                    }
                    .tint(.orange)
                    Image(systemName: "speaker.wave.3.fill")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.vertical, 4)
        .animation(.easeInOut(duration: 0.2), value: alarm.isEnabled)
        .onAppear {
            localVolume = alarm.volumeLevel
        }
        .onChange(of: alarm.volumeLevel) { _, newValue in
            localVolume = newValue
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
