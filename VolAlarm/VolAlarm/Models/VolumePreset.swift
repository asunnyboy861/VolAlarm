import Foundation

enum VolumePreset: String, CaseIterable, Identifiable {
    case whisper = "Whisper"
    case gentle = "Gentle"
    case moderate = "Moderate"
    case loud = "Loud"
    case maximum = "Maximum"

    var id: String { rawValue }

    var volume: Float {
        switch self {
        case .whisper: 0.15
        case .gentle: 0.35
        case .moderate: 0.65
        case .loud: 0.85
        case .maximum: 1.0
        }
    }

    var emoji: String {
        switch self {
        case .whisper: "\u{1F319}"
        case .gentle: "\u{1F305}"
        case .moderate: "\u{2600}\u{FE0F}"
        case .loud: "\u{1F50A}"
        case .maximum: "\u{1F4A5}"
        }
    }

    var icon: String {
        switch self {
        case .whisper: "moon.fill"
        case .gentle: "sunrise.fill"
        case .moderate: "sun.max.fill"
        case .loud: "speaker.wave.3.fill"
        case .maximum: "exclamationmark.triangle.fill"
        }
    }

    var description: String {
        switch self {
        case .whisper: "15% \u{2014} Gentle reminders"
        case .gentle: "35% \u{2014} Soft wake-up"
        case .moderate: "65% \u{2014} Balanced everyday"
        case .loud: "85% \u{2014} Heavy sleepers"
        case .maximum: "100% \u{2014} No mercy"
        }
    }

    static func nearest(to volume: Float) -> VolumePreset {
        VolumePreset.allCases.min(by: { abs($0.volume - volume) < abs($1.volume - volume) }) ?? .moderate
    }
}
