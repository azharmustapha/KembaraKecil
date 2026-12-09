/// A child profile stores only a nickname, birth month and a cartoon avatar
/// (privacy rule in AGENTS.md).
class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.nickname,
    required this.birthYear,
    required this.birthMonth,
    this.avatar = 0,
  });

  final String id;
  final String nickname;
  final int birthYear;
  final int birthMonth; // 1..12
  /// Index into [avatars].
  final int avatar;

  /// Animal avatars a child can pick. Emoji keep the APK small.
  static const avatars = ['🐘', '🐯', '🐰', '🐼', '🦊', '🐢', '🐥', '🦄'];

  String get avatarEmoji => avatars[avatar % avatars.length];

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
        'avatar': avatar,
      };

  /// Returns null for anything malformed, so bad stored data cannot crash the app.
  static ChildProfile? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'], name = raw['nickname'];
    final y = raw['birthYear'], m = raw['birthMonth'];
    if (id is! String || name is! String || y is! int || m is! int) return null;
    if (name.trim().isEmpty || m < 1 || m > 12 || y < 2000 || y > 2100) return null;
    final av = raw['avatar'];
    return ChildProfile(
      id: id,
      nickname: name.trim(),
      birthYear: y,
      birthMonth: m,
      avatar: av is int && av >= 0 && av < avatars.length ? av : 0,
    );
  }
}
