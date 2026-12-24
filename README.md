# StreetBeast

A SwiftUI calisthenics app for building interval workouts, tracking sessions and earning XP. The interface includes English and Serbian localization. The workout logic can be exercised separately from the iOS app and Firebase.

[Training plans](StreetBeast/Models/TrainingPlan.swift) · [Session totals](StreetBeast/Models/WorkoutSession.swift) · [XP progression](StreetBeast/Utils/XPLeveling.swift) · [Checks](Tests/main.swift)

## Follow one workout

Create a custom plan with 10 seconds of preparation, three 30-second exercise intervals and a 20-second rest. The planned duration is **120 seconds**. The session tracks three work intervals and one rest. Repeating a work step repeats its duration. A rest step always runs once.

The session model computes planned time from the normalized plan. Elapsed clock time can differ if someone pauses or finishes early.

| Stage | Code and behavior |
|---|---|
| Plan editor | [TrainingPlan](StreetBeast/Models/TrainingPlan.swift) trims exercise names, drops blank exercises and limits repeats to 1–20. Steps last at least five seconds. |
| Local storage | [TrainingPlanStore](StreetBeast/Services/TrainingPlanStore.swift) separates saved plans by account and guest scope. |
| Session history | [WorkoutSessionStore](StreetBeast/Services/WorkoutSessionStore.swift) manages saved workouts and summary data. |
| Workout XP | [WorkoutXP](StreetBeast/Utils/WorkoutXP.swift) awards ten points per minute, rounded, with a 20-point minimum for a positive duration. |
| Challenge levels | [XPLeveling](StreetBeast/Utils/XPLeveling.swift) awards 120 points per completed challenge. Ten levels use progressively larger thresholds. |

## Run the domain checks

With Swift installed, run the following command from the repository root. No iOS simulator, network or Firebase project is needed for this path.

```sh
sh Tests/run.sh
```

The script compiles the actual models and XP utilities into a temporary executable. It checks plan normalization, session counts and durations, encoding and decoding, negative inputs, level boundaries and overflow handling. GitHub Actions runs the same checks. This suite covers the workout domain only.

## Run the iOS app

1. Open `StreetBeast.xcodeproj` with Xcode 26 or newer and let Swift Package Manager resolve the Firebase dependencies.
2. Use the StreetBeast scheme and an iOS 26+ destination. For a physical device, select your signing team and configure the target capabilities.
3. For a separate development environment, register your own bundle ID in Firebase and use the matching local `GoogleService-Info.plist` in the app target. Account and synchronization flows depend on Firebase configuration and backend access.
4. Run the app and try a small custom plan. Relaunch to verify the session persists.

Debug launches preserve the current login and onboarding state. To deliberately replay onboarding, add `-resetOnboarding` in **Edit Scheme → Run → Arguments Passed On Launch**. This signs out the current user and clears the onboarding flag on each debug launch until you remove it.

## Project map

- [Views](StreetBeast/Views) contains onboarding, home, interval training and settings screens.
- [Services](StreetBeast/Services) handles persistence, authentication, notifications and sync.
- [Models](StreetBeast/Models) defines exercises, training plans, sessions and challenges.
- [Original product notes](StreetBeast/README.md) describe the intended experience. Some ideas there may still be design goals.
