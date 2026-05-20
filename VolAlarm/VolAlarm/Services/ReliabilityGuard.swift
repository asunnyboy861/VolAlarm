import Foundation
import Combine
@preconcurrency import AVFoundation
import UIKit

struct ReliabilityIssue: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let icon: String
    let severity: Severity

    enum Severity {
        case warning
        case critical
    }
}

@MainActor
final class ReliabilityGuard: ObservableObject {
    static let shared = ReliabilityGuard()

    @Published var issues: [ReliabilityIssue] = []

    private init() {}

    func checkAll() async {
        var found: [ReliabilityIssue] = []

        let notificationStatus = await checkNotificationPermission()
        if let issue = notificationStatus {
            found.append(issue)
        }

        if let batteryIssue = checkBattery() {
            found.append(batteryIssue)
        }

        if let bluetoothIssue = checkBluetooth() {
            found.append(bluetoothIssue)
        }

        if let lowPowerIssue = checkLowPowerMode() {
            found.append(lowPowerIssue)
        }

        issues = found
    }

    private func checkNotificationPermission() async -> ReliabilityIssue? {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        if settings.authorizationStatus == .denied {
            return ReliabilityIssue(
                title: "Notifications Denied",
                detail: "Alarms may not fire. Enable in Settings.",
                icon: "bell.slash.fill",
                severity: .critical
            )
        }
        return nil
    }

    private func checkBattery() -> ReliabilityIssue? {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        let state = UIDevice.current.batteryState
        if level >= 0 && level < 0.1 && state != .charging && state != .full {
            return ReliabilityIssue(
                title: "Low Battery",
                detail: "Battery below 10%. Charge your phone to ensure alarms fire.",
                icon: "battery.25",
                severity: .warning
            )
        }
        return nil
    }

    private func checkBluetooth() -> ReliabilityIssue? {
        let outputs = AVAudioSession.sharedInstance().currentRoute.outputs
        let hasBluetooth = outputs.contains { $0.portType == .bluetoothA2DP || $0.portType == .bluetoothHFP }
        if hasBluetooth {
            return ReliabilityIssue(
                title: "Bluetooth Connected",
                detail: "Alarm may play through Bluetooth headphones/speaker.",
                icon: "headphones",
                severity: .warning
            )
        }
        return nil
    }

    private func checkLowPowerMode() -> ReliabilityIssue? {
        if ProcessInfo.processInfo.isLowPowerModeEnabled {
            return ReliabilityIssue(
                title: "Low Power Mode",
                detail: "May affect background alarm playback.",
                icon: "bolt.horizontal.fill",
                severity: .warning
            )
        }
        return nil
    }
}
