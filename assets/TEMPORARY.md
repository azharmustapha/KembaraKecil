# Temporary assets (replace before launch)

| Item | Where | Now | Replace with |
| --- | --- | --- | --- |
| Narrator voice, BM and EN | `lib/core/services/audio_service.dart` | ElevenLabs lines in `assets/audio/voice/ms/` when the build has the API key; otherwise the phone's text-to-speech (Malay voice if installed, otherwise Indonesian) | Final narrator recordings with the same file names |
| Rain on a tin roof | `assets/audio/ambient/rain.wav` | Generated noise and drops, 20 s loop | A real recorded soundscape |
| Pond water rhythm | `assets/audio/ambient/pond.wav` | Generated water bed and plops, 12 s loop | Recorded pond sound with a gentle beat |
| Success chime | `assets/audio/ambient/chime.wav` | Generated two-note bell | Final sound design |
| Illustrations | Candle, owl, balloons and confetti are drawn in code; tiles, avatars and tokens use the phone's emoji | | Commissioned illustrations and token art |

Font: Nunito (SIL Open Font License, `assets/fonts/OFL.txt`) is final, not temporary.
