# MMA Tracker

A SwiftUI iOS app that helps combat-sport athletes (kickboxing, BJJ, MMA) balance
skill training, lifting, conditioning, mobility, and recovery. Weekly plans are
generated on-device using Apple Intelligence (FoundationModels), conditioned on
profile + recent HealthKit recovery data (HRV, resting HR, sleep, training load).

## Requirements

- macOS with **Xcode 26 or later**
- An **iOS 26+** target device or simulator. Plan generation requires an
  Apple-Intelligence-eligible device with the feature enabled.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) — `brew install xcodegen`

## Generate the Xcode project

```bash
xcodegen generate
open MMATracker.xcodeproj
```

In Xcode, select your development team under **Signing & Capabilities** for the
`MMATracker` target. The HealthKit capability is already declared in
`MMATracker/MMATracker.entitlements`.

## Project layout

```
MMATracker/
├── MMATrackerApp.swift              @main + ModelContainer
├── RootView.swift                   TabView host (or onboarding)
├── Models/                          SwiftData @Model types
├── Features/
│   ├── Today/                       today's session + recovery snapshot
│   ├── Plan/                        weekly plan + AI generation sheet
│   ├── History/                     logged sessions + weekly totals
│   └── Profile/                     athlete settings + onboarding
├── Services/
│   ├── AI/                          FoundationModels integration
│   ├── Health/                      HealthKit wrapper
│   └── Planning/                    plan mapping helpers
└── Resources/Info.plist
```

## Notes

- Persistence is local-only via SwiftData. CloudKit sync is intentionally out
  of scope for v1.
- The app degrades gracefully when HealthKit is denied or Apple Intelligence is
  unavailable.
