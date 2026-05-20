import SwiftData
import Foundation

@Model
final class Alarm {
    @Attribute(.unique) var id: UUID
    var time: Date
    var label: String
    var isEnabled: Bool
    var repeatDays: [Int]
    var volumeLevel: Float
    var soundName: String
    var fadeInSeconds: Int
    var snoozeEnabled: Bool
    var snoozeDuration: Int
    var maxSnoozeCount: Int
    var currentSnoozeCount: Int

    init(
        time: Date,
        label: String = "Alarm",
        volumeLevel: Float = 0.65,
        soundName: String = "Sunrise",
        fadeInSeconds: Int = 0,
        snoozeEnabled: Bool = true,
        snoozeDuration: Int = 9,
        maxSnoozeCount: Int = 3
    ) {
        self.id = UUID()
        self.time = time
        self.label = label
        self.isEnabled = true
        self.repeatDays = []
        self.volumeLevel = volumeLevel
        self.soundName = soundName
        self.fadeInSeconds = fadeInSeconds
        self.snoozeEnabled = snoozeEnabled
        self.snoozeDuration = snoozeDuration
        self.maxSnoozeCount = maxSnoozeCount
        self.currentSnoozeCount = 0
    }
}
