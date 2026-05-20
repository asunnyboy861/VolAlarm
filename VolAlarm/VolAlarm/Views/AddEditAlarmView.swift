import SwiftUI
import SwiftData

enum AlarmEditMode {
    case create
    case edit(Alarm)
}

struct AddEditAlarmView: View {
    let mode: AlarmEditMode
    @Environment(\.dismiss) private var dismiss
    @Environment(AlarmStore.self) private var store

    @State private var time: Date = Date()
    @State private var label: String = "Alarm"
    @State private var volumeLevel: Float = 0.65
    @State private var soundName: String = "Sunrise"
    @State private var fadeInSeconds: Int = 0
    @State private var snoozeEnabled: Bool = true
    @State private var snoozeDuration: Int = 9
    @State private var maxSnoozeCount: Int = 3
    @State private var repeatDays: [Int] = []
    @State private var selectedPreset: VolumePreset?

    private let availableSounds = [
        "Sunrise", "Beacon", "Chime", "Crystal",
        "Horizon", "Pulse", "Ripple", "Summit"
    ]

    private let fadeInOptions = [0, 10, 30, 60, 120]

    var body: some View {
        NavigationStack {
            Form {
                timeSection
                volumeSection
                soundSection
                fadeInSection
                snoozeSection
                repeatSection
                labelSection
            }
            .navigationTitle(isNewAlarm ? "New Alarm" : "Edit Alarm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
        }
        .onAppear {
            if case .edit(let alarm) = mode {
                time = alarm.time
                label = alarm.label
                volumeLevel = alarm.volumeLevel
                soundName = alarm.soundName
                fadeInSeconds = alarm.fadeInSeconds
                snoozeEnabled = alarm.snoozeEnabled
                snoozeDuration = alarm.snoozeDuration
                maxSnoozeCount = alarm.maxSnoozeCount
                repeatDays = alarm.repeatDays
                selectedPreset = VolumePreset.nearest(to: volumeLevel)
            }
        }
    }

    private var isNewAlarm: Bool {
        if case .edit = mode { return false }
        return true
    }

    private var timeSection: some View {
        Section {
            DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
        }
    }

    private var volumeSection: some View {
        Section {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "speaker.fill")
                        .foregroundStyle(.secondary)
                    Slider(value: $volumeLevel, in: 0.05...1.0, step: 0.05) {
                        Text("Volume")
                    } onEditingChanged: { editing in
                        if !editing {
                            AudioEngine.shared.previewVolume(soundName: soundName, volume: volumeLevel)
                        }
                    }
                    Image(systemName: "speaker.wave.3.fill")
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 8) {
                    Text(VolumePreset.nearest(to: volumeLevel).emoji)
                        .font(.title3)
                    Text("\(Int(volumeLevel * 100))%")
                        .font(.title2.bold().monospacedDigit())
                        .foregroundStyle(volumeColor)
                        .contentTransition(.numericText())
                }
            }
            .padding(.vertical, 8)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(VolumePreset.allCases) { preset in
                        VolumePresetButton(
                            preset: preset,
                            isSelected: selectedPreset?.id == preset.id
                        ) {
                            selectedPreset = preset
                            volumeLevel = preset.volume
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            AudioEngine.shared.previewVolume(soundName: soundName, volume: preset.volume)
                        }
                    }
                }
            }
        } header: {
            Text("Independent Volume")
        } footer: {
            Text("This volume is independent from your iPhone ringer volume.")
        }
    }

    private var soundSection: some View {
        Section {
            Picker("Sound", selection: $soundName) {
                ForEach(availableSounds, id: \.self) { sound in
                    Text(sound).tag(sound)
                }
            }
            Button {
                AudioEngine.shared.previewVolume(soundName: soundName, volume: volumeLevel)
            } label: {
                Label("Preview Sound", systemImage: "play.fill")
            }
        } header: {
            Text("Sound")
        }
    }

    private var fadeInSection: some View {
        Section {
            Picker("Fade-in", selection: $fadeInSeconds) {
                Text("Off").tag(0)
                Text("10 seconds").tag(10)
                Text("30 seconds").tag(30)
                Text("60 seconds").tag(60)
                Text("120 seconds").tag(120)
            }
        } header: {
            Text("Gradual Volume")
        } footer: {
            if fadeInSeconds > 0 {
                Text("Alarm starts silent and gradually reaches target volume over \(fadeInSeconds) seconds.")
            }
        }
    }

    private var snoozeSection: some View {
        Section {
            Toggle("Enable Snooze", isOn: $snoozeEnabled)
            if snoozeEnabled {
                Stepper("Duration: \(snoozeDuration) min", value: $snoozeDuration, in: 1...30, step: 1)
                Stepper("Max snoozes: \(maxSnoozeCount)", value: $maxSnoozeCount, in: 1...10, step: 1)
            }
        } header: {
            Text("Snooze")
        }
    }

    private var repeatSection: some View {
        Section {
            DayPickerView(selectedDays: $repeatDays)
        } header: {
            Text("Repeat")
        }
    }

    private var labelSection: some View {
        Section("Label") {
            TextField("Alarm Label", text: $label)
        }
    }

    private var volumeColor: Color {
        if volumeLevel < 0.3 { return .green }
        if volumeLevel < 0.7 { return .orange }
        return .red
    }

    private func save() {
        switch mode {
        case .create:
            store.addAlarm(
                time: time,
                label: label,
                volumeLevel: volumeLevel,
                soundName: soundName,
                fadeInSeconds: fadeInSeconds,
                snoozeEnabled: snoozeEnabled,
                snoozeDuration: snoozeDuration,
                maxSnoozeCount: maxSnoozeCount,
                repeatDays: repeatDays
            )
        case .edit(let alarm):
            store.updateAlarm(
                alarm,
                time: time,
                label: label,
                volumeLevel: volumeLevel,
                soundName: soundName,
                fadeInSeconds: fadeInSeconds,
                snoozeEnabled: snoozeEnabled,
                snoozeDuration: snoozeDuration,
                maxSnoozeCount: maxSnoozeCount,
                repeatDays: repeatDays
            )
        }
        dismiss()
    }
}

struct VolumePresetButton: View {
    let preset: VolumePreset
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(preset.emoji)
                    .font(.title3)
                Text(preset.rawValue)
                    .font(.caption2.bold())
                    .foregroundStyle(isSelected ? .white : .primary)
                Text("\(Int(preset.volume * 100))%")
                    .font(.caption2)
                    .foregroundStyle(isSelected ? .white : .secondary)
            }
            .frame(width: 72, height: 72)
            .background(isSelected ? Color.orange : Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
