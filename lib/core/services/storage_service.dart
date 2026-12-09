import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/child_profile.dart';
import '../models/rewards.dart';

/// Offline storage on the phone only. Stores language, child profiles and tokens.
abstract class AppStorage {
  String get language;
  Future<void> setLanguage(String lang);
  List<ChildProfile> get profiles;
  Future<void> setProfiles(List<ChildProfile> list);
  String? get activeProfileId;
  Future<void> setActiveProfileId(String? id);
  RewardBook rewardsOf(String childId);
  Future<void> setRewards(String childId, RewardBook book);
}

class HiveStorage implements AppStorage {
  HiveStorage(this._box);
  final Box<dynamic> _box;

  static Future<HiveStorage> open() async {
    await Hive.initFlutter();
    return HiveStorage(await Hive.openBox<dynamic>('kembarakecil_v1'));
  }

  @override
  String get language => _box.get('lang') == 'en' ? 'en' : 'ms';
  @override
  Future<void> setLanguage(String lang) => _box.put('lang', lang);

  @override
  List<ChildProfile> get profiles {
    final raw = _box.get('profiles');
    if (raw is! List) return [];
    return raw.map(ChildProfile.fromMap).whereType<ChildProfile>().toList();
  }

  @override
  Future<void> setProfiles(List<ChildProfile> list) =>
      _box.put('profiles', list.map((p) => p.toMap()).toList());

  @override
  String? get activeProfileId {
    final v = _box.get('active');
    return v is String ? v : null;
  }

  @override
  Future<void> setActiveProfileId(String? id) => _box.put('active', id);

  @override
  RewardBook rewardsOf(String childId) => RewardBook.fromMap(_box.get('rewards_$childId'));
  @override
  Future<void> setRewards(String childId, RewardBook book) => _box.put('rewards_$childId', book.toMap());
}

/// In-memory storage for tests.
class MemoryStorage implements AppStorage {
  String _lang = 'ms';
  List<ChildProfile> _profiles = [];
  String? _active;

  @override
  String get language => _lang;
  @override
  Future<void> setLanguage(String lang) async => _lang = lang;
  @override
  List<ChildProfile> get profiles => List.of(_profiles);
  @override
  Future<void> setProfiles(List<ChildProfile> list) async => _profiles = List.of(list);
  @override
  String? get activeProfileId => _active;
  @override
  Future<void> setActiveProfileId(String? id) async => _active = id;

  final Map<String, Map<String, int>> _rewards = {};
  @override
  RewardBook rewardsOf(String childId) => RewardBook(_rewards[childId]);
  @override
  Future<void> setRewards(String childId, RewardBook book) async => _rewards[childId] = book.toMap();
}
