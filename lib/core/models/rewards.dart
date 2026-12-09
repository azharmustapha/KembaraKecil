/// Appreciation tokens a child collects (owner request, 9 Dec 2026).
library;

import 'activities.dart';

/// Extra tokens unlocked by the total number of finished activities.
class Milestone {
  const Milestone(this.need, this.token);
  final int need;
  final Token token;
}

const milestones = [
  Milestone(3, Token('⭐', Bi('Bintang Kecil', 'Little Star'))),
  Milestone(10, Token('🏆', Bi('Piala Juara', 'Champion Cup'))),
  Milestone(25, Token('👑', Bi('Mahkota Kembara', 'Explorer Crown'))),
];

/// One child's tokens: how many times each activity was finished.
class RewardBook {
  RewardBook([Map<String, int>? counts]) : counts = Map.of(counts ?? const {});
  final Map<String, int> counts;

  int countOf(String activityId) => counts[activityId] ?? 0;
  int get total => counts.values.fold(0, (a, b) => a + b);
  bool has(String activityId) => countOf(activityId) > 0;

  List<Milestone> get reached => milestones.where((m) => total >= m.need).toList();

  /// Next milestone still to reach, or null when all are collected.
  Milestone? get next => milestones.where((m) => total < m.need).firstOrNull;

  /// Adds one token and returns the milestone just reached, if any.
  Milestone? add(String activityId) {
    final before = total;
    counts[activityId] = countOf(activityId) + 1;
    return milestones.where((m) => before < m.need && total >= m.need).firstOrNull;
  }

  Map<String, int> toMap() => Map.of(counts);

  static RewardBook fromMap(Object? raw) {
    final book = RewardBook();
    if (raw is Map) {
      raw.forEach((k, v) {
        if (k is String && v is int && v > 0) book.counts[k] = v;
      });
    }
    return book;
  }
}
