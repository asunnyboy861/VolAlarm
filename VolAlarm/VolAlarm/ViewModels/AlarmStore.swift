import Foundation
import SwiftData
import Observation
@preconcurrency import AVFoundation

@MainActor
@Observable
final class AlarmStore {
    var alarms: [Alarm] = []
    var ringingAlarm: Alarm?
    var showOnboarding = false
    var reliabilityIssues: [ReliabilityIssue] = []
    var snoozeCountdown: Int = 0
    var isSnoozing: Bool = false

    private var modelContext: ModelContext?
    private var snoozeTimer: Timer?

    func setup(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchAlarms()
        checkFirstLaunch()
    }

    func fetchAlarms() {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<Alarm>(sortBy: [SortDescriptor(\.time)])
        do {
            alarms = try modelContext.fetch(descriptor)
        } catch {
            print("Fetch error: \(error)")
        }
    }

    func addAlarm(
        time: Date,
        label: String,
        volumeLevel: Float,
        soundName: String,
        fadeInSeconds: Int,
        snoozeEnabled: Bool,
        snoozeDuration: Int,
        maxSnoozeCount: Int,
        repeatDays: [Int]
    ) {
        guard let modelContext else { return }
        let alarm = Alarm(
            time: time,
            label: label,
            volumeLevel: volumeLevel,
            soundName: soundName,
            fadeInSeconds: fadeInSeconds,
            snoozeEnabled: snoozeEnabled,
            snoozeDuration: snoozeDuration,
            maxSnoozeCount: maxSnoozeCount
        )
        alarm.repeatDays = repeatDays
        modelContext.insert(alarm)
        AlarmScheduler.shared.scheduleAlarm(alarm: alarm)
        try? modelContext.save()
        fetchAlarms()
    }

    func updateAlarm(
        _ alarm: Alarm,
        time: Date,
        label: String,
        volumeLevel: Float,
        soundName: String,
        fadeInSeconds: Int,
        snoozeEnabled: Bool,
        snoozeDuration: Int,
        maxSnoozeCount: Int,
        repeatDays: [Int]
    ) {
        guard let modelContext else { return }
        alarm.time = time
        alarm.label = label
        alarm.volumeLevel = volumeLevel
        alarm.soundName = soundName
        alarm.fadeInSeconds = fadeInSeconds
        alarm.snoozeEnabled = snoozeEnabled
        alarm.snoozeDuration = snoozeDuration
        alarm.maxSnoozeCount = maxSnoozeCount
        alarm.repeatDays = repeatDays

        AlarmScheduler.shared.cancelAlarm(alarm: alarm)
        if alarm.isEnabled {
            AlarmScheduler.shared.scheduleAlarm(alarm: alarm)
        }
        try? modelContext.save()
        fetchAlarms()
    }

    func deleteAlarm(_ alarm: Alarm) {
        guard let modelContext else { return }
        AlarmScheduler.shared.cancelAlarm(alarm: alarm)
        modelContext.delete(alarm)
        try? modelContext.save()
        fetchAlarms()
    }

    func updateVolume(alarm: Alarm, volume: Float) {
        guard let modelContext else { return }
        alarm.volumeLevel = volume
        if alarm.isEnabled {
            AlarmScheduler.shared.cancelAlarm(alarm: alarm)
            AlarmScheduler.shared.scheduleAlarm(alarm: alarm)
        }
        try? modelContext.save()
    }

    func toggleAlarm(_ alarm: Alarm) {
        guard let modelContext else { return }
        alarm.isEnabled.toggle()
        if alarm.isEnabled {
            AlarmScheduler.shared.scheduleAlarm(alarm: alarm)
            AudioEngine.shared.activateBackgroundAudio()
        } else {
            AlarmScheduler.shared.cancelAlarm(alarm: alarm)
        }
        try? modelContext.save()
        fetchAlarms()
    }

    func handleNotification(userInfo: [AnyHashable: Any]) {
        guard let alarmIdString = userInfo["alarmId"] as? String,
              let alarmId = UUID(uuidString: alarmIdString) else { return }

        let alarm = alarms.first { $0.id == alarmId }
        if let alarm {
            ringingAlarm = alarm
            alarm.currentSnoozeCount = 0
        }

        let volume = userInfo["volume"] as? Float ?? 0.65
        let soundName = userInfo["soundName"] as? String ?? "Sunrise"
        let fadeInSeconds = userInfo["fadeInSeconds"] as? Int ?? 0

        AudioEngine.shared.playAlarm(
            soundName: soundName,
            volume: volume,
            fadeInSeconds: fadeInSeconds
        )
    }

    func dismissRingingAlarm() {
        AudioEngine.shared.fadeOutAndStop()
        if let alarm = ringingAlarm {
            alarm.currentSnoozeCount = 0
        }
        ringingAlarm = nil
        cancelSnoozeCountdown()
    }

    func snoozeRingingAlarm() {
        guard let alarm = ringingAlarm else { return }

        if alarm.snoozeEnabled && alarm.currentSnoozeCount < alarm.maxSnoozeCount {
            alarm.currentSnoozeCount += 1
            AlarmScheduler.shared.scheduleSnooze(alarm: alarm, snoozeDuration: alarm.snoozeDuration)
            startSnoozeCountdown(seconds: alarm.snoozeDuration * 60)
        }

        AudioEngine.shared.snooze()
        ringingAlarm = nil
    }

    private func startSnoozeCountdown(seconds: Int) {
        cancelSnoozeCountdown()
        snoozeCountdown = seconds
        isSnoozing = true

        snoozeTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self else {
                    timer.invalidate()
                    return
                }
                self.snoozeCountdown -= 1
                if self.snoozeCountdown <= 0 {
                    self.cancelSnoozeCountdown()
                }
            }
        }
    }

    private func cancelSnoozeCountdown() {
        snoozeTimer?.invalidate()
        snoozeTimer = nil
        snoozeCountdown = 0
        isSnoozing = false
    }

    var snoozeCountdownText: String {
        let minutes = snoozeCountdown / 60
        let seconds = snoozeCountdown % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    func checkReliability() async {
        await ReliabilityGuard.shared.checkAll()
        reliabilityIssues = ReliabilityGuard.shared.issues
    }

    private func checkFirstLaunch() {
        let hasLaunched = UserDefaults.standard.bool(forKey: "hasLaunchedBefore")
        if !hasLaunched {
            showOnboarding = true
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
        }
    }

    func completeOnboarding() {
        showOnboarding = false
    }
}
