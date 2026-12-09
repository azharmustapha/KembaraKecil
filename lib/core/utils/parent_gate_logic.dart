import 'dart:math';

/// A text maths question for the parent gate (UR-06). Numbers are written as
/// words so a young child cannot simply tap the digits shown.
class MathQuestion {
  MathQuestion(this.a, this.b, this.add);

  final int a;
  final int b;
  final bool add;

  int get answer => add ? a + b : a - b;

  static MathQuestion random([Random? rng]) {
    final r = rng ?? Random();
    final add = r.nextBool();
    if (add) return MathQuestion(r.nextInt(8) + 2, r.nextInt(8) + 2, true);
    final a = r.nextInt(10) + 10; // 10..19
    return MathQuestion(a, r.nextInt(8) + 2, false);
  }

  String text(String lang) {
    final words = lang == 'en' ? _en : _ms;
    final op = add
        ? (lang == 'en' ? 'plus' : 'tambah')
        : (lang == 'en' ? 'minus' : 'tolak');
    return lang == 'en'
        ? 'What is ${words[a]} $op ${words[b]}?'
        : 'Berapakah ${words[a]} $op ${words[b]}?';
  }

  bool check(String input) => int.tryParse(input.trim()) == answer;

  static const _ms = [
    'kosong', 'satu', 'dua', 'tiga', 'empat', 'lima', 'enam', 'tujuh',
    'lapan', 'sembilan', 'sepuluh', 'sebelas', 'dua belas', 'tiga belas',
    'empat belas', 'lima belas', 'enam belas', 'tujuh belas', 'lapan belas',
    'sembilan belas',
  ];
  static const _en = [
    'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight',
    'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',
    'sixteen', 'seventeen', 'eighteen', 'nineteen',
  ];
}
