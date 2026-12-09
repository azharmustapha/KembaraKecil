#!/usr/bin/env python3
"""Make recorded narrator lines with ElevenLabs.

Reads the manifest from tool/voice_manifest.dart and writes one MP3 per line
into assets/audio/voice/<lang>/. Lines that already have a file are skipped,
so a cache keeps the character cost low.

Environment:
  ELEVENLABS_API_KEY   required; if missing the script does nothing.
  ELEVENLABS_VOICE_ID  optional; voice for Bahasa Melayu (and English unless
                       ELEVENLABS_VOICE_ID_EN is set).
  ELEVENLABS_VOICE_ID_EN optional.
  VOICE_LANGS          optional, default "ms" (beta 1 uses Bahasa Melayu).

Usage: python3 tool/gen_voice.py build/voice.json
"""
import json
import os
import sys
import time
import urllib.error
import urllib.request

DEFAULT_VOICE = "EXAVITQu4vr4xnSDxMaL"  # ElevenLabs premade voice; replace with a Malay voice from the Voice Library
MODEL = os.environ.get("ELEVENLABS_MODEL", "eleven_multilingual_v2")


def main() -> int:
    key = os.environ.get("ELEVENLABS_API_KEY", "").strip()
    if not key:
        print("ELEVENLABS_API_KEY not set: keeping the phone's text-to-speech voice.")
        return 0
    voice_ms = os.environ.get("ELEVENLABS_VOICE_ID", "").strip() or DEFAULT_VOICE
    voice_en = os.environ.get("ELEVENLABS_VOICE_ID_EN", "").strip() or voice_ms
    langs = set(os.environ.get("VOICE_LANGS", "ms").split(","))
    lines = json.load(open(sys.argv[1], encoding="utf-8"))
    made = skipped = failed = 0
    for line in lines:
        if line["lang"] not in langs:
            continue
        path = line["file"]
        if os.path.exists(path) and os.path.getsize(path) > 0:
            skipped += 1
            continue
        os.makedirs(os.path.dirname(path), exist_ok=True)
        voice = voice_en if line["lang"] == "en" else voice_ms
        payload = {
            "text": line["text"],
            "model_id": MODEL,
            "voice_settings": {"stability": 0.55, "similarity_boost": 0.75, "style": 0.3, "speed": 0.9},
        }
        if "multilingual_v2" not in MODEL:
            payload["language_code"] = line["lang"]
        body = json.dumps(payload).encode()
        req = urllib.request.Request(
            f"https://api.elevenlabs.io/v1/text-to-speech/{voice}?output_format=mp3_44100_64",
            data=body,
            headers={"xi-api-key": key, "Content-Type": "application/json", "Accept": "audio/mpeg"},
        )
        for attempt in range(3):
            try:
                with urllib.request.urlopen(req, timeout=60) as r:
                    data = r.read()
                with open(path, "wb") as f:
                    f.write(data)
                made += 1
                break
            except urllib.error.HTTPError as e:
                msg = e.read().decode(errors="replace")[:300]
                print(f"HTTP {e.code} for {path}: {msg}")
                if e.code in (401, 403):
                    return 1
                time.sleep(2 * (attempt + 1))
            except Exception as e:  # network hiccup
                print(f"error for {path}: {e}")
                time.sleep(2 * (attempt + 1))
        else:
            failed += 1
    print(f"voice lines: {made} made, {skipped} already there, {failed} failed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
