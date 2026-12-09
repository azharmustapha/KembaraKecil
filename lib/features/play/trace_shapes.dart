/// Dotted pictures to trace with a finger, by age band. Points are in a 0..1
/// square. Pure Dart so the coverage maths can be unit tested.
library;

import 'dart:math' as math;

import '../../core/models/activities.dart' show Bi;
import '../../core/models/age_band.dart';

class P {
  const P(this.x, this.y);
  final double x, y;
  double dist(P o) => math.sqrt((x - o.x) * (x - o.x) + (y - o.y) * (y - o.y));
}

class TraceShape {
  const TraceShape(this.name, this.reveal, this.strokes);
  final Bi name;
  /// Picture shown when the shape is finished.
  final String reveal;
  final List<List<P>> strokes;

  /// Evenly spaced dots along every stroke.
  List<P> dots({double spacing = 0.045}) {
    final out = <P>[];
    for (final s in strokes) {
      out.add(s.first);
      var carry = 0.0;
      for (var i = 1; i < s.length; i++) {
        final a = s[i - 1], b = s[i];
        final len = a.dist(b);
        var t = spacing - carry;
        while (t <= len) {
          final f = t / len;
          out.add(P(a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f));
          t += spacing;
        }
        carry = len - (t - spacing);
      }
    }
    return out;
  }
}

List<P> _poly(List<List<double>> xy) => [for (final p in xy) P(p[0], p[1])];

List<P> _param(double Function(double) fx, double Function(double) fy, {int n = 48}) =>
    [for (var i = 0; i <= n; i++) P(fx(i / n), fy(i / n))];

final _line = TraceShape(const Bi('Garis lurus', 'Straight line'), '🐛', [_poly([[0.1, 0.5], [0.9, 0.5]])]);
final _wave = TraceShape(const Bi('Ombak', 'Waves'), '🌊',
    [_param((t) => 0.08 + 0.84 * t, (t) => 0.5 + 0.15 * math.sin(t * math.pi * 4))]);
final _circle = TraceShape(const Bi('Bulatan', 'Circle'), '☀️',
    [_param((t) => 0.5 + 0.36 * math.sin(t * 2 * math.pi), (t) => 0.5 - 0.36 * math.cos(t * 2 * math.pi))]);
final _triangle = TraceShape(const Bi('Segi tiga', 'Triangle'), '🍕',
    [_poly([[0.5, 0.12], [0.88, 0.85], [0.12, 0.85], [0.5, 0.12]])]);
final _heart = TraceShape(const Bi('Hati', 'Heart'), '❤️', [
  _param(
    (t) => 0.5 + 0.022 * 16 * math.pow(math.sin(t * 2 * math.pi), 3),
    (t) {
      final a = t * 2 * math.pi;
      return 0.47 - 0.022 * (13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a));
    },
    n: 64,
  ),
]);
final _star = TraceShape(const Bi('Bintang', 'Star'), '⭐', [
  [
    for (var i = 0; i <= 10; i++)
      P(0.5 + (i.isEven ? 0.4 : 0.17) * math.sin(i * math.pi / 5), 0.53 - (i.isEven ? 0.4 : 0.17) * math.cos(i * math.pi / 5)),
  ],
]);
final _house = TraceShape(const Bi('Rumah', 'House'), '🏠', [
  _poly([[0.2, 0.45], [0.2, 0.88], [0.8, 0.88], [0.8, 0.45]]),
  _poly([[0.12, 0.5], [0.5, 0.14], [0.88, 0.5]]),
]);
final _letterA = TraceShape(const Bi('Huruf A, A untuk Ayam', 'Letter A, A for Apple'), '🐔', [
  _poly([[0.18, 0.88], [0.5, 0.12], [0.82, 0.88]]),
  _poly([[0.32, 0.58], [0.68, 0.58]]),
]);
final _fish = TraceShape(const Bi('Ikan', 'Fish'), '🐟', [
  _param((t) => 0.45 + 0.3 * math.cos(t * 2 * math.pi), (t) => 0.5 + 0.2 * math.sin(t * 2 * math.pi)),
  _poly([[0.75, 0.5], [0.92, 0.32], [0.92, 0.68], [0.75, 0.5]]),
]);

/// Three shapes per band, from easy to harder.
List<TraceShape> traceShapesFor(AgeBand band) => switch (band) {
      AgeBand.bayi || AgeBand.comel => [_line, _wave, _circle],
      AgeBand.penjelajah => [_triangle, _heart, _star],
      AgeBand.pengembara => [_house, _letterA, _fish],
    };

/// Tracks which dots the finger has covered.
class TraceProgress {
  TraceProgress(this.dots, {this.radius = 0.07, this.needed = 0.85});
  final List<P> dots;
  final double radius;
  final double needed;
  late final List<bool> hit = List.filled(dots.length, false);

  void touch(P p) {
    for (var i = 0; i < dots.length; i++) {
      if (!hit[i] && dots[i].dist(p) <= radius) hit[i] = true;
    }
  }

  double get covered => dots.isEmpty ? 1 : hit.where((h) => h).length / dots.length;
  bool get done => covered >= needed;
}
