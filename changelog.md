# Changelog

Completed changes to KembaraKecil. Planned work is in [todo.md](todo.md). No version of the app has been released.

## Unreleased

### Fixed — 2026-12-09 (Beta 1, build 4)
- Tiup Lilin and Burung Hantu stopped hearing the child after level 1 on a real phone: the chime and narrator took the audio focus and the recorder paused for good. The microphone now ignores audio-focus changes, is resumed after each level line, and is not counted while the narrator speaks (so the phone's own speaker cannot blow a candle).

### Added — 2026-12-09 (Beta 1)
- Welcome screen with a "Jom Masuk!" button (no password or account yet), then "Siapa nak main hari ini?" with each child's avatar. Up to 3 child profiles in the beta.
- Dashboard by age band: Taman Bayi (0–2), Taman Si Comel (2–3), Hutan Penjelajah (4–5), Angkasa Pengembara (6+), each with its own colours. Only activities for the child's age are listed; Family Pass activities sit under "Akan datang".
- Appreciation tokens: one per finished activity, a badge strip on the dashboard, a full collection screen and milestone badges at 3, 10 and 25.
- Praise with confetti at the end of each set and between levels. Tiup Lilin now has 3 levels (1, 2, 3 candles) and Burung Hantu 3 levels (1, 2, 3 owls).
- New activities: Lukis Ikut Titik (finger tracing of dotted pictures by age), Pop Belon, Teka Bayang, Kad Memori, Pemburu Warna, Pemburu Bentuk.
- Recorded narrator support: `tool/voice_manifest.dart` lists every fixed line and `tool/gen_voice.py` makes Bahasa Melayu MP3s with ElevenLabs in GitHub Actions when the `ELEVENLABS_API_KEY` secret is set. Without it, the phone's text-to-speech speaks.
- APK builds also run on `claude/**` branches.
- Checks run 9 Dec 2026 in a cloud build: `flutter analyze` reports no issues and 40 unit and widget tests pass. Screens were checked in a web build. Not yet tried on a real phone.

### Added — 2026-12-09 (Flutter app)
- Flutter 3.50.2 app for Android and iOS: first-run child profile (nickname and birth month only), home screen with 4 modules, one-tap BM/EN switch, parent gate and parent zone, Screen-Sleep, and the 8 free activities from the dossier. Family Pass activities appear locked.
- Microphone games read the sound level on the phone and discard the audio. Narration uses the phone's text-to-speech and the sounds are generated placeholders; see `assets/TEMPORARY.md`.
- Checks run 9 Dec 2026 in a cloud build: `flutter analyze` reports no issues and 26 unit and widget tests pass. No Android or iOS build or real-phone test has been run yet.

### Changed — 2026-12-09
- The project is now the sensory co-play phone app in the owner's Master Dossier (v1.1), copied to `docs/KembaraKecil_Master_Doc.html`.
- The earlier family outing finder (requirements, place list, Next.js web app) moved to `archive/outing-planner/` for reference. Its own history is in `archive/outing-planner/changelog.md`.
- New README, contributor guide and backlog. Owner decisions recorded: first-release activities for age 2+, baby activities in phase 2, temporary narrator voices for now.
