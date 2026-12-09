# KembaraKecil — Contributor Guide

Last reviewed: 9 December 2026 (Asia/Kuala_Lumpur).

## Source of truth

The owner's Master Dossier, [docs/KembaraKecil_Master_Doc.html](docs/KembaraKecil_Master_Doc.html) (v1.1, October 2026, status "approved for development"), defines the product: business goals and KPIs, pricing, the activity matrix (free vs premium), user requirements UR-01 to UR-10, the tech stack, folder layout and roadmap. Where this guide and the dossier differ, the dossier wins unless an owner decision below says otherwise.

Everything under `archive/` belongs to an abandoned idea (a family outing finder) and must not be used for the app.

## Owner decisions

| Date | Decision |
| --- | --- |
| 9 Dec 2026 | The product is the sensory co-play app in the dossier, not an outing finder. |
| 9 Dec 2026 | Child profiles store age from 0. First-release activities target age 2 and up, as in the dossier. Baby (0–2) activities come in phase 2, after the beta. |
| 9 Dec 2026 | Use temporary narrator voices for now. Final BM and EN narration will replace them. |
| 9 Dec 2026 | Build order: foundation, then the 8 free activities, then an Android APK for the owner to try. Supabase, RevenueCat and FPX/DuitNow/TNG payments come after, when the owner provides accounts and keys. |

## Product principles

- **Screen-lite.** Target at least 75% of session time with the screen dimmed or off (dossier KPI). Screens use calm earth tones (sage green, terracotta, warm sand), rounded fonts, slow transitions; no neon, no fast animation, no video ads.
- **Co-play.** Instructions speak to the parent and child together. Controls the parent uses are large and placed low on the screen for one-handed use (UR-04).
- **Bilingual.** Bahasa Melayu and English, switched with one tap without a download (UR-01).
- **Privacy for children.** Microphone audio is analysed on the device only and never recorded or uploaded (UR-02). Collect no more child data than a nickname and birth month. Follow Google Play Families and Apple Kids Category rules. No third-party analytics or ads in child-facing screens.
- **Parent gate.** Settings, subscription and anything that leaves the app sit behind a text maths question (UR-06).
- **Safety.** Activities that use household objects (cold spoon, warm towel, pillows) say what an adult must check first. Never suggest hot water, small objects a child could swallow, or unsupervised climbing.

## Technology

Per the dossier: Flutter (stable, 3.24 or later) for Android and iOS; `record` and `just_audio` for microphone level and playback; `hive_flutter` for offline profiles and cache; Supabase and RevenueCat later. Pin actual versions in `pubspec.lock` and record the Flutter version in the README.

Folder layout follows dossier section 3.2 (`lib/core/...`, `lib/features/<module>/...`, `assets/audio/{bm,en,ambient}`, `test/`).

## Working rules

1. Read the dossier section for a feature before building it, and cite the UR or activity name in commits.
2. Keep detection logic (breath and voice thresholds, timers, gates) in pure Dart classes with unit tests; widgets stay thin.
3. Run `flutter analyze` and `flutter test` before handing work over, and record what ran in the changelog. Say plainly what was not tested, especially on real phones and microphones.
4. Never commit keys. Supabase and RevenueCat keys go in an untracked `.env`.
5. Temporary assets (placeholder voices, sounds, drawings) must be listed in `assets/TEMPORARY.md` so they can be replaced before launch.
