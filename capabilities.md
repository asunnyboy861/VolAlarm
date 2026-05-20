# Capabilities Configuration

## Analysis
Based on operation guide analysis:
- "后台" / "background" / "音频" / "audio" → Background Modes (Audio) REQUIRED
- "通知" / "notification" / "提醒" / "alarm" → Push Notifications REQUIRED (local notifications)
- No iCloud/sync keywords detected → iCloud NOT needed
- No HealthKit/health keywords detected → HealthKit NOT needed
- No Camera/photo keywords detected → Camera NOT needed
- No Location/map keywords detected → Location NOT needed
- No Watch/Apple Watch keywords detected → Apple Watch NOT needed
- No "购买" / "订阅" / "会员" / "premium" keywords for IAP → IAP NOT needed (paid download)
- No Siri/voice keywords detected → Siri NOT needed

## Auto-Configured Capabilities
| Capability | Status | Method |
|------------|--------|--------|
| Background Modes (Audio) | ✅ Configured | Info.plist UIBackgroundModes = audio |
| Push Notifications (Local) | ✅ Configured | UNUserNotificationCenter used in code (no entitlements needed for local) |

## Manual Configuration Required
None — all capabilities are auto-configured.

## No Configuration Needed
| Capability | Reason |
|------------|--------|
| iCloud | App is fully local, no sync needed |
| HealthKit | No health data tracking |
| Camera/Photo Library | No photo capture or selection |
| Location Services | No location features |
| Apple Watch | No Watch companion |
| In-App Purchase | Paid download model, no IAP |
| Siri | No voice commands |
| Sign in with Apple | No authentication needed |

## Verification
- Build succeeded after configuration: ⏳ Pending (will verify in build step)
- All entitlements correct: ✅ (Info.plist UIBackgroundModes configured)
