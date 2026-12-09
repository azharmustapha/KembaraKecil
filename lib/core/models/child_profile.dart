/// A child profile stores only a nickname and birth month (privacy rule in AGENTS.md).
class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.nickname,
    required this.birthYear,
    required this.birthMonth,
  });

  final String id;
  final String nickname;
  final int birthYear;
  final int birthMonth; // 1..12

  /// First-release activities are for age 2 and up (owner decision, 9 Dec 2026).
  static const int firstReleaseMinMonths = 24;

  int ageInMonths(DateTime now) {
    final m = (now.year - birthYear) * 12 + (now.month - birthMonth);
    return m < 0 ? 0 : m;
  }

  bool isBaby(DateTime now) => ageInMonths(now) < firstReleaseMinMonths;

  Map<String, Object> toMap() => {
        'id': id,
        'nickname': nickname,
        'birthYear': birthYear,
        'birthMonth': birthMonth,
      };

  /// Returns null for anything malformed, so bad stored data cannot crash the app.
  static ChildProfile? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'], name = raw['nickname'];
    final y = raw['birthYear'], m = raw['birthMonth'];
    if (id is! String || name is! String || y is! int || m is! int) return null;
    if (name.trim().isEmpty || m < 1 || m > 12 || y < 2000 || y > 2100) return null;
    return ChildProfile(id: id, nickname: name.trim(), birthYear: y, birthMonth: m);
  }
}
