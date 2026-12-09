# Changelog

Completed changes to KembaraKecil. Planned work is in [todo.md](todo.md). No version of the app has been released.

## Unreleased

### Added — 2026-12-09 (Flutter app)
- Flutter 3.50.2 app for Android and iOS: first-run child profile (nickname and birth month only), home screen with 4 modules, one-tap BM/EN switch, parent gate and parent zone, Screen-Sleep, and the 8 free activities from the dossier. Family Pass activities appear locked.
- Microphone games read the sound level on the phone and discard the audio. Narration uses the phone's text-to-speech and the sounds are generated placeholders; see `assets/TEMPORARY.md`.
- Checks run 9 Dec 2026 in a cloud build: `flutter analyze` reports no issues and 26 unit and widget tests pass. No Android or iOS build or real-phone test has been run yet.

### Changed — 2026-12-09
- The project is now the sensory co-play phone app in the owner's Master Dossier (v1.1), copied to `docs/KembaraKecil_Master_Doc.html`.
- The earlier family outing finder (requirements, place list, Next.js web app) moved to `archive/outing-planner/` for reference. Its own history is in `archive/outing-planner/changelog.md`.
- New README, contributor guide and backlog. Owner decisions recorded: first-release activities for age 2+, baby activities in phase 2, temporary narrator voices for now.
