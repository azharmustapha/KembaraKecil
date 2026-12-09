/// Age ranges. The dashboard look and the activity list follow the child's band.
library;

import 'activities.dart' show Bi;

enum AgeBand {
  /// 0 to 23 months. Baby modules come in phase 2 (owner decision 9 Dec 2026);
  /// until then a few gentle activities are shown to play together.
  bayi(0, 23, Bi('Taman Bayi', 'Baby Garden'), Bi('0–2 tahun', '0–2 years'), '🍼'),
  comel(24, 47, Bi('Taman Si Comel', 'Little Garden'), Bi('2–3 tahun', '2–3 years'), '🌼'),
  penjelajah(48, 71, Bi('Hutan Penjelajah', 'Explorer Jungle'), Bi('4–5 tahun', '4–5 years'), '🌳'),
  pengembara(72, 999, Bi('Angkasa Pengembara', 'Space Voyager'), Bi('6 tahun ke atas', '6 years and up'), '🚀');

  const AgeBand(this.minMonths, this.maxMonths, this.title, this.range, this.emoji);
  final int minMonths;
  final int maxMonths;
  final Bi title;
  final Bi range;
  final String emoji;

  static AgeBand of(int months) =>
      AgeBand.values.firstWhere((b) => months >= b.minMonths && months <= b.maxMonths, orElse: () => AgeBand.pengembara);
}
