# Quietra

> **Manage neighbourhood noise log fairly**

A modern, clean, and user-friendly Flutter Android application designed for calm, objective, and privacy-respecting neighbourhood noise logging.

## Key Features

- **Calm Onboarding**: Introduces Quietra's three fairness pillars — objective records, balanced context, and privacy by default.
- **Quiet Hours Dashboard**: Live indicator showing whether the current time falls inside your configured quiet-hours window, plus summary stats and recent entries.
- **Guided Fair Logging**:
  - Choose a noise source (Music & Bass, Construction, Pets, Traffic & Engines, Gathering, Appliances).
  - Rate perceived loudness on a 1–10 scale with approximate dB guidance.
  - Select duration, date/time (with automatic quiet-hours tagging), general area, privacy toggle, and fairness context (*One-off event*, *Recurring pattern*, *Work / unavoidable*, *Already discussed*).
- **Searchable & Filterable Log History**: Filter by category, resolution status, or keyword search.
- **Resolution Tracking**: Calm status progression (`Logged` → `Shared` → `Acknowledged` → `Resolved`) with follow-up notes.
- **Fairness Insights & Export**: 7-day stacked activity chart (quiet hours vs. daytime), source breakdown bars, and one-tap **Copy Fair Summary Report** to clipboard.
- **Custom Settings**: Configure quiet-hours start/end times, default privacy mode, view Community Fairness Guidelines, restore sample logs, or clear all logs.

## Project Structure

```text
Quietra-App/
├── android/                  # Android Gradle, Manifest, adaptive icon & MainActivity
├── lib/
│   ├── main.dart             # App entry point & onboarding gate
│   ├── models/
│   │   └── noise_log.dart    # Data models, enums, quiet-hours logic & formatters
│   ├── screens/
│   │   ├── app_shell.dart
│   │   ├── home_screen.dart
│   │   ├── insights_screen.dart
│   │   ├── log_detail_screen.dart
│   │   ├── log_noise_screen.dart
│   │   ├── logs_screen.dart
│   │   ├── settings_screen.dart
│   │   └── welcome_screen.dart
│   ├── state/
│   │   └── noise_log_store.dart  # ChangeNotifier store, analytics & report builder
│   ├── theme/
│   │   └── quietra_theme.dart    # Material 3 calm sage/sand theme tokens
│   └── widgets/
│       ├── noise_log_card.dart
│       ├── quietra_logo.dart
│       └── weekly_chart.dart
├── test/
│   └── widget_test.dart
├── analysis_options.yaml
└── pubspec.yaml
```

## Getting Started

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.2+ / Dart 3.2+).
2. Run:
   ```bash
   flutter pub get
   flutter test
   flutter run
   ```
3. To build an Android APK:
   ```bash
   flutter build apk --release
   ```

> **Note**: This project currently uses an in-memory `NoiseLogStore` pre-populated with realistic sample entries so every screen works immediately out of the box. You can swap it with `shared_preferences`, `sqflite`, or a backend sync layer when needed.
