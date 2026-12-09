# KembaraKecil — Backlog

Updated: 9 December 2026 (Asia/Kuala_Lumpur). Based on the Master Dossier roadmap (section 4) and the owner decisions in [AGENTS.md](AGENTS.md). Tick an item only when it is done and checked.

## Now (agreed 9 Dec 2026)

### 1. Documentation
- [x] Archive the outing-finder work in `archive/outing-planner/`.
- [x] Make the Master Dossier the main reference; new README, guide, backlog and changelog.

### 2. Flutter foundation (dossier phase 1)
- [x] Create the Flutter project with the dossier folder layout and linter.
- [x] Earth-tone theme (sage green, terracotta, warm sand) and rounded font.
- [x] Child profiles: nickname and birth month, age from 0; activities shown for age 2+ (UR-01 profile part).
- [x] One-tap BM/EN switch (UR-01).
- [x] Screen-Sleep: dim by 85% after 10 seconds without touch during physical phases (UR-03).
- [x] Parent gate with a random text maths question (UR-06).

### 3. The 8 free activities (dossier phase 2, free tier)
- [x] On-device `MicService`: breath intensity and sustained-voice detection, noise filter, no recording (UR-02). Thresholds and the 150 ms latency still need checking on real phones.
- [x] Oral-Motor: Tiup Lilin Hari Jadi; Burung Hantu "Aaaaa".
- [x] Scavenger Hunt: Sentuhan Kapas Lembut; Logam Sejuk Dapur; large "Dah Jumpa!" button (UR-04).
- [x] Animal Moves: Lompat Katak Kolam; Bangau Satu Kaki.
- [x] Calm: Nafas Hidu Bunga, Tiup Sup; Hujan Atap Zink with a 5-minute timer and 60-second fade-out (UR-05).
- [x] Temporary BM/EN narrator voices, listed in `assets/TEMPORARY.md`.

### 4. Try it
- [ ] Build an Android APK for the owner's phone and note which checks ran on a real device.

## Next (needs owner accounts or content)
- [ ] Tune microphone thresholds (`core/utils/level_detectors.dart`) on real phones.
- [ ] Final narrator recordings in BM and EN.
- [ ] Daily Surprise rotating free activity.
- [ ] Premium activities (20 in the dossier matrix) and the gold-leaf lock with a 10-second audio preview (UR-08).
- [ ] Supabase schema for profiles and weekly sensory exposure; sensory radar dashboard (UR-09).
- [ ] RevenueCat with Google Play and Apple IAP; FPX/DuitNow and Touch 'n Go web checkout (UR-07).
- [ ] Offline activity packs under 50 MB (UR-10).
- [ ] Microphone calibration on budget and flagship phones sold in Malaysia.
- [ ] Closed beta with 25 families (children 2–4) and a privacy self-audit for Google Families and Apple Kids.

## Phase 2 (after beta)
- [ ] Baby (0–2) activities, designed with the owner.
