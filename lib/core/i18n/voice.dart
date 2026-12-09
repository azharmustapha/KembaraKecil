/// Every fixed line the narrator speaks outside activity steps. Keeping them
/// here lets tool/voice_manifest.dart list them for recorded (ElevenLabs) voice.
library;

import 'dart:convert';

import '../models/activities.dart';
import '../models/rewards.dart';

class V {
  static const welcome = Bi('Selamat datang ke Kembara Kecil! Jom main bersama.', "Welcome to Kembara Kecil! Let's play together.");
  static const whoPlays = Bi('Siapa nak main hari ini?', 'Who is playing today?');

  static const candleIntro = Bi('Hari jadi! Tarik nafas dalam-dalam dan tiup lilin ini.', "It's a birthday! Take a deep breath and blow out the candle.");
  static const candle2 = Bi('Sekarang ada dua lilin. Tiup satu-satu!', 'Now there are two candles. Blow them one by one!');
  static const candle3 = Bi('Tiga lilin! Tiup kuat-kuat!', 'Three candles! Blow hard!');
  static const candleOut = Bi('Fuhh!', 'Whoosh!');

  static const owlIntro = Bi('Burung hantu mengantuk. Kejutkan dia dengan bunyi Aaaaa yang panjang!', 'The owl is sleepy. Wake it up with a long Aaaaa!');
  static const owl2 = Bi('Dua burung hantu masih tidur. Aaaaa!', 'Two owls are still asleep. Aaaaa!');
  static const owl3 = Bi('Tiga burung hantu! Bunyi Aaaaa yang panjang sekali!', 'Three owls! A really long Aaaaa!');
  static const owlAwake = Bi('Hu hu!', 'Hoo hoo!');

  static const inhale = Bi('Hidu bunga…', 'Smell the flower…');
  static const exhale = Bi('Tiup sup…', 'Blow the soup…');
  static const calmDone = Bi('Tenang dan damai. Hebat.', 'Calm and still. Well done.');

  static const traceIntro = Bi('Letak jari pada titik hijau dan ikut garis putus-putus.', 'Put your finger on the green dot and follow the dotted line.');
  static const balloonIntro = Bi('Belon terbang! Sentuh belon untuk pecahkannya.', 'Balloons are flying! Tap them to pop.');
  static const shadowIntro = Bi('Bayang siapa ini? Sentuh gambar yang sama.', 'Whose shadow is this? Tap the matching picture.');
  static const shadowTry = Bi('Hampir! Cuba lagi.', 'Almost! Try again.');
  static const memoryIntro = Bi('Buka dua kad. Cari gambar yang sama!', 'Open two cards. Find the matching pictures!');

  static const levelUp = [
    Bi('Bagus! Jom ke tahap seterusnya.', "Good job! On to the next level."),
    Bi('Syabas! Tahap seterusnya lebih mencabar.', 'Well done! The next level is a bit harder.'),
  ];

  /// Said with the confetti when a whole set is finished.
  static const praise = [
    Bi('Tahniah!', 'Congratulations!'),
    Bi('Hebat!', 'Amazing!'),
    Bi('Syabas!', 'Well done!'),
    Bi('Bagus sekali!', 'Good job!'),
    Bi('Pandainya!', 'So clever!'),
  ];

  static Bi gotToken(Token t) => Bi('Kamu dapat ${t.name.ms}!', 'You got the ${t.name.en}!');

  /// All fixed lines, for the voice manifest.
  static List<Bi> all() => [
        welcome, whoPlays, candleIntro, candle2, candle3, candleOut, owlIntro, owl2, owl3, owlAwake,
        inhale, exhale, calmDone, traceIntro, balloonIntro, shadowIntro, shadowTry, memoryIntro,
        ...levelUp, ...praise,
        for (final a in activities) ...[for (final s in a.steps) s.say, if (a.free) gotToken(a.token)],
        for (final m in milestones) gotToken(m.token),
      ];
}

/// File name for a recorded line: FNV-1a 32-bit hash of the text, as hex.
String voiceKey(String text) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode(text.trim())) {
    h ^= b;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h.toRadixString(16).padLeft(8, '0');
}
