# KembaraKecil · Little Steps Co-Play

A screen-lite phone app for children aged 2 and up, played together with a parent. The phone gives short audio cues and then dims its screen, so the child's attention moves to touch, sound, breath, movement and the parent.

The product specification is the owner's Master Dossier: [docs/KembaraKecil_Master_Doc.html](docs/KembaraKecil_Master_Doc.html) (v1.1). Backlog: [todo.md](todo.md). Contributor guide: [AGENTS.md](AGENTS.md). Change log: [changelog.md](changelog.md).

## What works now

**Beta 1 (9 Dec 2026):** welcome screen with no password, "who is playing" picker, a dashboard themed by age band (0–2, 2–3, 4–5, 6+) that lists only that age's activities, appreciation tokens with a collection screen, confetti praise after each set, levelled sets (1, 2, 3 candles), and new activities: Lukis Ikut Titik, Pop Belon, Teka Bayang, Kad Memori, Pemburu Warna and Pemburu Bentuk. Narration in Bahasa Melayu uses ElevenLabs recordings when the `ELEVENLABS_API_KEY` secret is set in GitHub (optional variable `ELEVENLABS_VOICE_ID`), otherwise the phone's text-to-speech.

Earlier foundation:

- First run asks for the child's nickname and birth month (nothing else is stored).
- Home screen with the 4 modules: 8 free activities and 16 Family Pass activities shown with a gold-leaf lock.
- One-tap BM/EN switch (UR-01), parent gate with a maths question in words (UR-06), parent zone for language, child profile, Family Pass info and privacy.
- Screen-Sleep: dims 85% after 10 seconds without touch during physical steps (UR-03).
- The 8 free activities:
  - **Tiup Lilin** and **Burung Hantu**: the microphone level is read on the phone only, never recorded (UR-02).
  - **Kapas Lembut** and **Logam Sejuk**: a big "Dah Jumpa!" button at the bottom of the screen (UR-04).
  - **Lompat Katak** and **Bangau Satu Kaki**: narrated timed steps.
  - **Hidu Bunga, Tiup Sup**: a breathing leaf, 3 s in and 4 s out.
  - **Hujan Atap Zink**: stops after 5 minutes with a 60-second fade-out (UR-05).
- Children under 2 see a note that baby activities are coming.

Voices and sounds are temporary: see [assets/TEMPORARY.md](assets/TEMPORARY.md). Not built yet: Supabase, RevenueCat and payments, the sensory dashboard, offline packs and the Daily Surprise.

## Requirements

- Flutter 3.50.2 (stable) with Dart 3.14. This project was created and tested with that version.
- Android Studio or the Android SDK for Android builds; Xcode on a Mac for iOS.

## Commands

```bash
flutter pub get        # install packages (versions locked in pubspec.lock)
flutter analyze        # lints
flutter test           # unit and widget tests
flutter run            # run on a connected phone or emulator
flutter build apk      # Android APK in build/app/outputs/flutter-apk/
```

## Layout

```text
lib/
  app.dart, main.dart
  core/constants/     theme (sage, terracotta, sand)
  core/i18n/          BM/EN interface text
  core/models/        child profile, activity matrix (all activity text, BM and EN)
  core/services/      app state, storage (hive_ce), audio (TTS + just_audio), microphone (record)
  core/utils/         breath and voice detectors, parent gate maths
  core/widgets/       Screen-Sleep, parent gate, activity frame, guided step runner
  features/           home, profile, oral_motor, calm_mode, parent_zone
assets/audio/ambient/ temporary sounds
test/                 detector, model and widget tests
```

Scavenger Hunt and Animal Moves share one guided-activity screen (`core/widgets/guided_activity.dart`), driven by each activity's narrated steps in `core/models/activities.dart`.

## Earlier work

An earlier idea for this folder, a family outing finder website, is kept for reference in [archive/outing-planner](archive/outing-planner/ARCHIVED.md). It is not part of the app.
