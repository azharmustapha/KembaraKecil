// Prints every fixed narrator line as JSON for tool/gen_voice.py:
//   dart run tool/voice_manifest.dart > build/voice.json
// ignore_for_file: avoid_print
import 'dart:convert';

import 'package:kembarakecil/core/i18n/voice.dart';

void main() {
  final seen = <String>{};
  final out = <Map<String, String>>[];
  for (final line in V.all()) {
    for (final (lang, text) in [('ms', line.ms), ('en', line.en)]) {
      final file = 'assets/audio/voice/$lang/${voiceKey(text)}.mp3';
      if (seen.add(file)) out.add({'lang': lang, 'text': text.trim(), 'file': file});
    }
  }
  print(const JsonEncoder.withIndent('  ').convert(out));
}
