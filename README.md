# Alphabet Training App

A playful Flutter application designed to help children practice alphabet stroke writing with guided video repetition, optional Tamil voice playback, and Bluetooth command support for an external board.

## Overview

This repository contains:

- A Flutter app in `alphabet_stroke_flutter/`
- Utility scripts in `scripts/`
- A packaged APK artifact at the repository root

The app flow is optimized for simple, focused practice:

1. Intro screen with branded animation
2. Home screen with a clear "Start Training" action
3. Letter selection (A-Z)
4. Repetition count selection (1-99)
5. Practice playback with automatic loop counting

## Feature Highlights

- Animated onboarding and child-friendly visual design
- A-Z stroke training videos
- English/Tamil language toggle
- Tamil mode support with separate WAV audio playback
- Repetition control (choose how many times to replay)
- Bluetooth LE integration with `AlphabetBoard` hardware
- Automatic STOP command on practice completion

## Tech Stack

| Layer | Technology |
|---|---|
| UI | Flutter (Material 3) |
| Language | Dart |
| Video | `video_player` |
| Audio | `audioplayers` |
| BLE | `flutter_blue_plus` |
| Script tooling | Node.js |

## Project Structure

```text
.
|-- alphabet_stroke_flutter/
|   |-- lib/
|   |   |-- main.dart
|   |   |-- screens/
|   |   |-- services/
|   |-- assets/
|   |   |-- videos/processed/
|   |   `-- videos/tamil_voice/
|   |-- android/
|   |-- ios/
|   |-- linux/
|   |-- macos/
|   `-- windows/
|-- scripts/
|   |-- package.json
|   `-- replace_audio.js
|-- alphabet training with tamil and english.apk
`-- LICENSE
```

## Getting Started

### Prerequisites

- Flutter SDK (stable)
- Dart SDK compatible with `sdk: ^3.8.0`
- Android Studio or VS Code with Flutter extension
- A connected emulator/device

### Run Locally

```bash
cd alphabet_stroke_flutter
flutter pub get
flutter run
```

## Bluetooth Hardware Integration

The app is configured to scan for a BLE device named:

- `AlphabetBoard`

Behavior:

- On the frequency screen, the app attempts BLE connection automatically.
- On start practice, the selected letter command is sent to hardware.
- On completion or manual exit, `STOP` is sent when connected.

BLE service implementation is in:

- `alphabet_stroke_flutter/lib/services/ble_service.dart`

## Localization Mode

Language toggle behavior:

- English: plays the audio embedded in the stroke video
- Tamil: mutes video audio and plays matching Tamil WAV assets

Tamil audio assets are stored in:

- `alphabet_stroke_flutter/assets/videos/tamil_voice/`

## Utility Scripts

The `scripts/` folder includes helper tooling for media handling.

Example:

- `replace_audio.js`

If needed:

```bash
cd scripts
npm install
node replace_audio.js
```

## Build Notes

- Multi-platform Flutter folders are included (Android, iOS, Windows, macOS, Linux, Web).
- Repository currently includes large media artifacts and an APK, managed with Git LFS where required.

## License

This project is licensed under the terms in [LICENSE](LICENSE).
