import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import '../i18n/voice.dart';

/// Narration and ambient sound. A line is played from a recorded file in
/// `assets/audio/voice/LANG/KEY.mp3` when the build has one (made with
/// ElevenLabs by tool/gen_voice.py); otherwise the phone's text-to-speech
/// speaks it (TEMPORARY, see assets/TEMPORARY.md).
abstract class AudioService {
  void setLanguage(String lang);
  Future<void> say(String text);
  Future<void> stopSpeaking();
  Future<void> playLoop(String asset, {double volume = 1});
  Future<void> playOnce(String asset);
  Future<void> fadeOutLoop(Duration over);
  Future<void> stopLoop();
}

class DeviceAudioService implements AudioService {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _loop = AudioPlayer();
  final AudioPlayer _fx = AudioPlayer();
  final AudioPlayer _voice = AudioPlayer();
  Set<String>? _recorded;
  bool _ready = false;
  String _lang = 'ms';

  Future<void> _init() async {
    if (_ready) return;
    _ready = true;
    await _tts.awaitSpeakCompletion(true);
    await _tts.setSpeechRate(0.42); // calm, slower than default
    await _tts.setPitch(1.05);
  }

  @override
  void setLanguage(String lang) {
    _lang = lang;
  }

  Future<void> _applyLanguage() async {
    if (_lang == 'en') {
      await _tts.setLanguage('en-US');
      return;
    }
    // Malay voice if the phone has one; Indonesian is the closest fallback.
    for (final code in ['ms-MY', 'id-ID']) {
      final ok = await _tts.isLanguageAvailable(code);
      if (ok == true || ok == 1) {
        await _tts.setLanguage(code);
        return;
      }
    }
  }

  Future<Set<String>> _recordedLines() async {
    if (_recorded != null) return _recorded!;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _recorded = manifest.listAssets().where((a) => a.startsWith('assets/audio/voice/')).toSet();
    } catch (_) {
      _recorded = {};
    }
    return _recorded!;
  }

  @override
  Future<void> say(String text) async {
    final file = 'assets/audio/voice/$_lang/${voiceKey(text)}.mp3';
    try {
      if ((await _recordedLines()).contains(file)) {
        await _tts.stop();
        await _voice.setAsset(file);
        await _voice.play(); // completes when the line ends
        return;
      }
    } catch (_) {
      // Fall through to text-to-speech.
    }
    try {
      await _voice.stop();
      await _init();
      await _applyLanguage();
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // A missing TTS engine must never stop the activity.
    }
  }

  @override
  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
      await _voice.stop();
    } catch (_) {}
  }

  @override
  Future<void> playLoop(String asset, {double volume = 1}) async {
    await _loop.setAsset(asset);
    await _loop.setLoopMode(LoopMode.one);
    await _loop.setVolume(volume);
    unawaited(_loop.play());
  }

  @override
  Future<void> playOnce(String asset) async {
    try {
      await _fx.setAsset(asset);
      await _fx.seek(Duration.zero);
      unawaited(_fx.play());
    } catch (_) {}
  }

  /// Lowers the loop volume smoothly to zero (UR-05: 60-second fade-out).
  @override
  Future<void> fadeOutLoop(Duration over) async {
    const steps = 30;
    final start = _loop.volume;
    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(over ~/ steps);
      await _loop.setVolume(start * (1 - i / steps));
    }
    await _loop.stop();
  }

  @override
  Future<void> stopLoop() => _loop.stop();
}

/// Silent stand-in for tests; records what would have been said.
class SilentAudioService implements AudioService {
  final List<String> said = [];
  String lang = 'ms';
  @override
  void setLanguage(String l) => lang = l;
  @override
  Future<void> say(String text) async => said.add(text);
  @override
  Future<void> stopSpeaking() async {}
  @override
  Future<void> playLoop(String asset, {double volume = 1}) async {}
  @override
  Future<void> playOnce(String asset) async {}
  @override
  Future<void> fadeOutLoop(Duration over) async {}
  @override
  Future<void> stopLoop() async {}
}
