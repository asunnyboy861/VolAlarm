# VolAlarm - iOS Development Guide

## Executive Summary

**VolAlarm** is an independent volume control alarm clock for iPhone. It solves the critical pain point that iOS has no per-alarm volume control — users are forced to choose between being jolted awake by a blaring alarm or oversleeping because they turned down the ringer volume the night before.

**Product Vision**: Every alarm deserves its own volume. Morning alarms can be loud while reminders stay soft. No more heart-attack wake-ups or overslept mornings.

**Target Audience**: US iPhone users aged 18-45 who use alarms daily and are frustrated by iOS's lack of independent alarm volume control.

**Key Differentiators**:
1. **Per-Alarm Volume Control** — Each alarm has its own volume level (5%-100%), independent of system ringer volume
2. **Volume Presets** — One-tap switching between Whisper (15%), Gentle (35%), Moderate (65%), Loud (85%), Maximum (100%)
3. **Gradual Volume Fade-In** — Alarm volume increases from 0% to target over 10-120 seconds
4. **Flexible Snooze** — Custom snooze duration (1-30 min) and max snooze count (1-10), surpassing iOS 26's 1-15 min limit
5. **Reliability Guard** — Auto-detects notification permissions, background audio, battery level, Bluetooth, and low power mode
6. **Zero Dependencies** — No cloud, no network, no analytics, no ads, no subscriptions

**Monetization**: Paid download $2.99 — zero ads, zero IAP, zero subscriptions. Full functionality from first launch.

## Competitive Analysis

| App | Price | Strengths | Weaknesses | VolAlarm Advantage |
|-----|-------|-----------|------------|-------------------|
| **Alarmy** | Free + $4.99/mo | 75M users, wake-up missions, sleep tracking | Expensive subscription, bloated features, no per-alarm volume | One-time $2.99, focused on volume control, no subscription fatigue |
| **Sleep Cycle** | Free + $39.99/yr | Smart wake-up, sleep analysis, ambient sounds | Expensive yearly subscription, no independent volume control | One-time purchase, per-alarm volume, no subscription needed |
| **Loud Alarm Clock (BLITZ)** | Free + $3.99 | Extra loud sounds, 3M+ downloads | Only focuses on "loud", no gentle/gradual option, no per-alarm volume | Volume precision — both loud AND soft, per-alarm control |
| **AlarmTune** | Free + IAP | Independent volume per alarm, presets | New app, limited trust, basic features | More complete snooze control + reliability guard + proven UX |
| **iOS Native Clock** | Free | Built-in, reliable, zero cost | No per-alarm volume, fixed 9-min snooze, no fade-in | Complete volume control + flexible snooze + gradual wake-up |
| **Alarm Clock for Me** | $3.99 | Gradual volume increase, shake to snooze, weather | No per-alarm volume, volume tied to system | Per-alarm independent volume + volume presets + fade-in |

**Market Gap**: No existing app combines per-alarm independent volume control + volume presets + gradual fade-in + flexible snooze + reliability checking in a one-time purchase model.

## Feature Inventory

### Primary Features

| # | Feature | User Operation Flow | Data Input | Processing | Data Output | Persistence | Acceptance Criteria |
|---|---------|--------------------|------------|------------|-------------|-------------|---------------------|
| 1 | Add Alarm | 1. Tap "+" button → 2. Set time in picker → 3. Adjust volume slider → 4. Tap Save | Time, label, volume level, repeat days, sound, snooze settings, fade-in | Validate time, create Alarm model, schedule notification, activate background audio | New alarm appears in list with volume slider visible | SwiftData Alarm entity | Alarm saved, scheduled, and visible in list |
| 2 | Per-Alarm Volume Control | 1. Drag volume slider on alarm row → 2. See percentage update → 3. Hear preview beep | Volume level 0.05-1.0 (5%-100%) in 0.05 steps | Update alarm.volumeLevel, match nearest VolumePreset, play preview sound | Slider position updates, percentage text updates, preset emoji updates | SwiftData auto-save via @Bindable | Volume value persists, preview plays, preset matches |
| 3 | Volume Presets | 1. Tap preset button (Whisper/Gentle/Moderate/Loud/Maximum) → 2. Slider animates to preset value | Preset selection | Calculate volume from preset, update alarm.volumeLevel | Slider moves to preset position, percentage updates | SwiftData auto-save | One tap changes volume to exact preset value |
| 4 | Gradual Volume Fade-In | 1. In edit alarm → 2. Select fade-in duration (Off/10s/30s/60s/120s) → 3. Save | Fade-in seconds (0, 10, 30, 60, 120) | On alarm fire: start at volume 0.0, increment by timer every 0.5s until target reached | Volume progress bar fills gradually during alarm ringing | alarm.fadeInSeconds in SwiftData | Alarm starts silent, gradually reaches target volume in specified duration |
| 5 | Flexible Snooze | 1. In edit alarm → 2. Set snooze duration (1-30 min) → 3. Set max snooze count (1-10) | Snooze duration, max snooze count | On snooze: schedule new alarm after snoozeDuration, increment snoozeCount | Snooze countdown displayed, alarm re-fires after snooze | alarm.snoozeDuration, alarm.snoozeCount in SwiftData | Snooze respects custom duration and max count |
| 6 | Alarm Scheduling | 1. Toggle alarm on → 2. System schedules notification + activates background audio | Alarm time, repeat days | Calculate next fire date, register UNNotification, configure AVAudioSession | Notification scheduled, background audio active | UNNotification with alarm metadata | Alarm fires at correct time with independent volume |
| 7 | Alarm Ringing UI | 1. Alarm fires → 2. Full-screen ringing view appears → 3. Tap STOP or SNOOZE | Stop/Snooze tap | Play AVAudioPlayer at alarm.volumeLevel, apply fade-in if configured | Full-screen UI with time, label, volume indicator, STOP/SNOOZE buttons | None (ephemeral UI) | Full-screen UI shows, audio plays at correct volume, buttons work |
| 8 | Reliability Guard | 1. App enters foreground → 2. Auto-check runs → 3. Issues displayed in banner | None (auto-triggered) | Check notification permission, background audio, battery, Bluetooth, low power mode | Status banner: green (all OK) or yellow with actionable issues | None (runtime checks) | Issues detected and displayed with actionable guidance |
| 9 | Edit Alarm | 1. Tap alarm card → 2. Modify any field → 3. Tap Save | Modified alarm fields | Validate changes, reschedule notification, update SwiftData | Alarm updated in list, notification rescheduled | SwiftData auto-save | Changes persist and alarm reschedules correctly |
| 10 | Delete Alarm | 1. Swipe left on alarm row → 2. Tap Delete | Alarm ID | Cancel notification, delete from SwiftData | Alarm removed from list | SwiftData delete | Alarm deleted and notification cancelled |
| 11 | Toggle Alarm On/Off | 1. Tap toggle switch on alarm row | isEnabled boolean | If on: schedule notification + activate background audio; If off: cancel notification | Toggle state updates, volume slider shows/hides | alarm.isEnabled in SwiftData | Toggle persists, notification scheduled/cancelled |
| 12 | Sound Selection | 1. In edit alarm → 2. Tap Sound row → 3. Select from built-in sounds | Sound file name | Update alarm.soundFileName, update notification sound | Selected sound name displayed | alarm.soundFileName in SwiftData | Selected sound plays when alarm fires |

### Sub-Features & Detail Interactions

| # | Parent Feature | Sub-Feature | Detail Description | Interaction Pattern |
|---|---------------|-------------|-------------------|--------------------|
| 1.1 | Add Alarm | Time Picker | iOS native DatePicker in wheels style for hour/minute/AM-PM selection | Scroll wheel |
| 1.2 | Add Alarm | Label Input | Text field for alarm name (e.g., "Morning Wakeup") | Text input |
| 1.3 | Add Alarm | Repeat Days | 7 circular buttons for S/M/T/W/T/F/S, orange when selected | Tap toggle |
| 2.1 | Volume Control | Inline Slider | Volume slider embedded directly in alarm list row, only visible when alarm is enabled | Drag slider |
| 2.2 | Volume Control | Volume Preview | Short beep plays at current volume level while dragging slider | Continuous during drag |
| 2.3 | Volume Control | Percentage Display | Monospaced percentage text (e.g., "65%") updates in real-time | Auto-update |
| 2.4 | Volume Control | Preset Emoji | Emoji indicator (🌙/🌅/☀️/🔊/💥) auto-matches nearest preset | Auto-update |
| 3.1 | Volume Presets | Whisper | 🌙 15% — for gentle reminders, partner-friendly | Tap button |
| 3.2 | Volume Presets | Gentle | 🌅 35% — soft morning wake-up | Tap button |
| 3.3 | Volume Presets | Moderate | ☀️ 65% — balanced everyday alarm | Tap button |
| 3.4 | Volume Presets | Loud | 🔊 85% — for heavy sleepers | Tap button |
| 3.5 | Volume Presets | Maximum | 💥 100% — maximum volume, no mercy | Tap button |
| 4.1 | Fade-In | Progress Display | During fade-in: progress bar + percentage shows current volume level | Auto-update during fade-in |
| 5.1 | Snooze | Snooze Countdown | Time remaining until next alarm fire displayed after snooze | Auto-update |
| 8.1 | Reliability Guard | Notification Permission Check | Detects if notification authorization is denied | Auto on foreground |
| 8.2 | Reliability Guard | Background Audio Check | Detects if background audio category is properly configured | Auto on foreground |
| 8.3 | Reliability Guard | Battery Check | Warns if battery < 10% | Auto on foreground |
| 8.4 | Reliability Guard | Bluetooth Detection | Warns if Bluetooth headphones connected (alarm plays through them) | Auto on foreground |
| 8.5 | Reliability Guard | Low Power Mode | Warns that Low Power Mode may affect background playback | Auto on foreground |
| 12.1 | Sound Selection | Built-in Sounds | Pre-loaded .caf alarm sounds (Sunrise, Beep, Chime, etc.) | Tap to preview, tap to select |

### Cross-Feature Dependencies

| Dependency | Source Feature | Target Feature | Data Passed | Trigger Condition |
|------------|---------------|----------------|-------------|-------------------|
| Add → List | Add Alarm | Alarm List | New Alarm object | User saves new alarm |
| Volume → Preview | Volume Control | Audio Engine | volumeLevel, soundFileName | User drags slider |
| Volume → Preset | Volume Control | Volume Presets | volumeLevel | Slider value changes |
| Preset → Volume | Volume Presets | Volume Control | Preset volume value | User taps preset button |
| Toggle → Schedule | Toggle Alarm | Alarm Scheduling | isEnabled state | User toggles switch |
| Schedule → Ring | Alarm Scheduling | Alarm Ringing | Alarm metadata (volume, sound, fade-in) | Alarm fire time reached |
| Ring → Snooze | Alarm Ringing | Flexible Snooze | snoozeDuration, snoozeCount | User taps SNOOZE |
| Snooze → Schedule | Flexible Snooze | Alarm Scheduling | Next fire time | Snooze activated |
| Foreground → Guard | App Lifecycle | Reliability Guard | None | App enters foreground |
| Guard → Banner | Reliability Guard | Reliability Banner | Array of ReliabilityIssue | Issues detected |
| Edit → Reschedule | Edit Alarm | Alarm Scheduling | Updated alarm fields | User saves edits |
| Delete → Cancel | Delete Alarm | Alarm Scheduling | Alarm ID | User deletes alarm |

## Apple Design Guidelines Compliance

- **Human Interface Guidelines - Notifications**: Use UNUserNotificationCenter for local notifications; content includes alarm metadata for in-app handling
- **HIG - Audio**: Configure AVAudioSession with `.playback` category and `.mixWithOthers` option; respect other apps' audio
- **HIG - Dark Mode**: Dark mode first design with pure black (#000000) background for OLED optimization and bedroom use
- **HIG - Accessibility**: VoiceOver labels on all controls; Dynamic Type support for time display; high contrast ratios
- **HIG - Haptics**: UIImpactFeedbackGenerator on preset button taps and toggle switches
- **App Store Review 2.1**: No silent audio loops for background keep-alive (violates guidelines); use proper Background Modes Audio capability
- **App Store Review 3.1**: Paid download with full functionality — no hidden charges, no IAP, no subscription
- **App Store Review 5.1**: Zero data collection, zero network requests, zero analytics — Privacy Nutrition Label all "No"

## Technical Architecture

- **Language**: Swift 5.9+ / Swift 6.0 concurrency
- **Framework**: SwiftUI (primary), AVFoundation (audio), UserNotifications (scheduling)
- **Data**: SwiftData with @Model for Alarm entity
- **Architecture**: MVVM — Views bind to @Bindable models, logic in Service singletons (AudioEngine, AlarmScheduler, FadeInEngine, ReliabilityGuard)
- **Audio**: AVAudioPlayer for alarm playback with per-player volume control; AVAudioSession configured for background playback
- **Notifications**: UNUserNotificationCenter as fallback when app is killed; primary path uses AVAudioPlayer
- **No Third-Party Dependencies**: Zero external packages

## Module Structure

```
VolAlarm/
├── VolAlarmApp.swift              — App entry point, SwiftData container
├── Models/
│   ├── Alarm.swift                — SwiftData @Model
│   └── VolumePreset.swift         — Volume preset enum
├── Views/
│   ├── AlarmListView.swift        — Main alarm list with inline volume sliders
│   ├── AlarmRowView.swift         — Single alarm row with volume slider
│   ├── AddEditAlarmView.swift     — Add/edit alarm form
│   ├── AlarmRingingView.swift     — Full-screen ringing UI
│   ├── ReliabilityBanner.swift    — Status banner for reliability issues
│   ├── SoundPickerView.swift      — Sound selection list
│   └── SettingsView.swift         — App settings + about + support
├── ViewModels/
│   └── AlarmStore.swift           — Observable alarm CRUD operations
├── Services/
│   ├── AudioEngine.swift          — AVAudioPlayer singleton, volume control, fade-in
│   ├── AlarmScheduler.swift       — UNNotification scheduling + rescheduling
│   ├── FadeInEngine.swift         — Gradual volume increase timer
│   └── ReliabilityGuard.swift     — Permission & status checker
└── Resources/
    └── Sounds/                    — Built-in .caf alarm sound files
```

## Data Flow Diagram

### Feature 1: Add Alarm
```
User Input: Time, Label, Volume, Repeat Days, Sound, Snooze, Fade-in
    │
ViewModel: AddEditAlarmView → AlarmStore.addAlarm()
    │
Model: Alarm SwiftData @Model → auto-persist
    │
Service: AlarmScheduler.schedule(alarm:) → UNNotification + AudioEngine.activateBackgroundAudio()
    │
Display: AlarmListView → AlarmRowView renders new alarm with volume slider
```

### Feature 2: Per-Alarm Volume Control
```
User Input: Drag volume slider (0.05-1.0, step 0.05)
    │
ViewModel: @Bindable alarm.volumeLevel → SwiftData auto-save
    │
Processing: VolumePreset.nearest(to:) → update alarm.volumePreset
    │
Service: AudioEngine.previewVolume(soundFileName:, volume:) → play short beep
    │
Display: Slider position + percentage text + preset emoji update in real-time
```

### Feature 3: Volume Presets
```
User Input: Tap preset button (Whisper/Gentle/Moderate/Loud/Maximum)
    │
ViewModel: alarm.volumeLevel = preset.rawValue → SwiftData auto-save
    │
Display: Slider animates to preset position, percentage updates, emoji updates
    │
Service: AudioEngine.previewVolume() plays beep at new volume
```

### Feature 4: Gradual Volume Fade-In
```
Trigger: Alarm fire time reached
    │
Service: AlarmScheduler triggers → App receives notification
    │
Service: AudioEngine.playAlarm(volume:, fadeInSeconds:) → player.volume = 0.0 → player.play()
    │
Processing: FadeInEngine.start() → Timer every 0.5s → increment player.volume
    │
Display: AlarmRingingView shows progress bar filling from 0% to target%
    │
Completion: player.volume = targetVolume, timer stops
```

### Feature 5: Flexible Snooze
```
User Input: Tap SNOOZE on ringing view
    │
Processing: Increment currentSnoozeCount, check against maxSnoozeCount
    │
Service: AlarmScheduler.schedule snooze alarm after snoozeDuration minutes
    │
Display: AlarmRingingView dismisses, snooze countdown begins
    │
Re-fire: After snoozeDuration, alarm rings again (loop until max count or STOP)
```

### Feature 6: Alarm Scheduling (Primary Path)
```
Trigger: alarm.isEnabled = true
    │
Service: AlarmScheduler.schedule(alarm:)
    │
Processing: Calculate nextFireDate → Create UNCalendarNotificationTrigger → Add request
    │
Service: AudioEngine.activateBackgroundAudio() → AVAudioSession.setCategory(.playback)
    │
Fire: At alarm time → App receives notification → AudioEngine.playAlarm()
    │
Fallback: If app killed → UNNotification fires with system sound → User taps to reopen app
```

### Feature 7: Alarm Ringing UI
```
Trigger: Alarm fires (via notification or app foreground)
    │
Service: AudioEngine.playAlarm(soundFileName:, volume:, fadeInSeconds:)
    │
Display: Full-screen AlarmRingingView
    │   - Large time display
    │   - Alarm label
    │   - Current volume percentage + progress bar
    │   - Fade-in progress (if active)
    │   - SNOOZE button (gray) + STOP button (orange)
    │
User Action: STOP → AudioEngine.stopAlarm() + dismiss view
User Action: SNOOZE → Schedule snooze + dismiss view
```

### Feature 8: Reliability Guard
```
Trigger: App enters foreground (.task modifier)
    │
Service: ReliabilityGuard.checkAll() async
    │
Checks:
    ├─ UNUserNotificationCenter.notificationSettings → authorization status
    ├─ AVAudioSession category → .playback configured?
    ├─ AVAudioSession.currentRoute.outputs → Bluetooth detected?
    ├─ UIDevice.current.batteryLevel → < 10%?
    └─ ProcessInfo.isLowPowerModeEnabled → true?
    │
Display: ReliabilityBanner
    ├─ No issues → "All alarms set — sleep well!" (green)
    └─ Issues found → "Tap to fix alarm issues" (yellow) → expandable list with actions
```

## Implementation Flow

1. **Project Setup**: Create Xcode project with SwiftUI, SwiftData, minimum iOS 17.0
2. **Data Model**: Implement Alarm @Model with all fields (volumeLevel, volumePreset, fadeInSeconds, snoozeDuration, snoozeCount, etc.)
3. **VolumePreset Enum**: Create enum with 5 cases (whisper/gentle/moderate/loud/maximum) and nearest() matching
4. **AudioEngine**: Implement singleton with AVAudioSession configuration, AVAudioPlayer playback, volume control, fade-in timer, preview
5. **AlarmScheduler**: Implement UNNotification scheduling, cancellation, rescheduling, nextFireDate calculation
6. **FadeInEngine**: Implement timer-driven gradual volume increase
7. **ReliabilityGuard**: Implement async permission and status checks
8. **AlarmListView**: Main list with inline volume sliders, empty state, reliability banner
9. **AlarmRowView**: Single alarm row with time, label, repeat days, toggle, volume slider
10. **AddEditAlarmView**: Full alarm editing form with time picker, volume section, presets, label, repeat, sound, snooze, fade-in
11. **AlarmRingingView**: Full-screen ringing UI with STOP/SNOOZE buttons, volume display, fade-in progress
12. **SoundPickerView**: Built-in sound selection list
13. **SettingsView**: App info, support contact, version
14. **Background Modes**: Configure Audio background mode in Xcode capabilities
15. **Notification Category**: Register VALARM_CATEGORY with custom actions
16. **Testing**: Verify alarm scheduling, volume control, fade-in, snooze, reliability checks

## UI/UX Design Specifications

### Color Scheme
| Element | Color | Hex |
|---------|-------|-----|
| Main Background | Pure Black | #000000 |
| Card Background | iOS Dark Gray | #1C1C1E |
| Primary Accent | Orange | #FF9500 |
| Primary Text | White | #FFFFFF |
| Secondary Text | iOS Gray | #8E8E93 |
| Success | Green | #30D158 |
| Warning | Yellow | #FFD60A |
| Danger | Red | #FF453A |
| Volume Slider | Orange | #FF9500 |
| Toggle | Orange | #FF9500 |

### Typography
| Usage | Font | Size | Weight |
|-------|------|------|--------|
| Alarm Time | SF Pro | 48pt | Light |
| Alarm Label | SF Pro | 15pt | Regular |
| Volume Percentage | SF Pro Mono | 13pt | Medium |
| Day Abbreviations | SF Pro | 10pt | Regular |
| Button Text | SF Pro | 17pt | Semibold |
| Status Banner | SF Pro | 13pt | Regular |

### Layout Rules
- Card spacing: 12pt
- Card corner radius: 16pt
- Card padding: 16pt
- Volume slider: Only visible when alarm.isEnabled = true
- Swipe to delete: iOS standard interaction
- Tap card: Navigate to edit page
- Time font: 48pt Light — large and clear for sleepy eyes

### Animations
| Interaction | Animation | Duration |
|-------------|-----------|----------|
| Toggle switch | Elastic scale | 0.2s |
| Volume slider drag | Real-time preview sound | Instant |
| Preset button tap | Slider elastic movement | 0.3s |
| Alarm ringing | Pulse animation on bell icon | Loop |
| Fade-in | Progress bar fill | 10-120s |
| Delete alarm | Swipe + fade out | 0.3s |
| Save alarm | Success checkmark + haptic | 0.5s |

## Code Generation Rules

- MVVM + SwiftData: Views bind to @Bindable models, logic in Service singletons
- Swift Concurrency: Use async/await, avoid data races
- Audio Session: Only use `.playback` category + `.mixWithOthers` option
- Volume Control: ONLY modify AVAudioPlayer.volume, NEVER modify system volume
- Background Playback: Use Background Modes Audio, NO silent audio loops (violates App Store rules)
- Notification Fallback: UNUserNotification as fallback when app is killed
- Data Persistence: SwiftData auto-manages, no manual Core Data stack
- UI Framework: Pure SwiftUI, minimum iOS 17.0
- No Third-Party Dependencies: Zero external packages
- Privacy Compliance: Zero data collection, zero network requests, zero analytics
- One feature per module, high cohesion, low coupling
- Semantic naming, clear file structure
- Never add comments in code unless asked
- Apple native first: prioritize SwiftUI/Swift

## Build & Deployment Checklist

1. Verify Xcode project targets iOS 17.0+
2. Verify Background Modes → Audio capability enabled
3. Verify Info.plist includes UIBackgroundModes: audio
4. Verify all .caf sound files included in bundle
5. Build for iPhone and iPad simulators
6. Test alarm scheduling with UNNotification
7. Test volume control with AVAudioPlayer
8. Test fade-in with FadeInEngine
9. Test snooze functionality
10. Test reliability guard checks
11. Push to GitHub repository
12. Deploy policy pages to GitHub Pages
13. Generate App Store metadata
14. Submit to App Store Review
