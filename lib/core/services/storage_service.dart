import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/child_profile.dart';

/// Offline storage on the phone only. Stores language and child profiles.
abstract class AppStorage {
  String get language;
  Future<void> setLanguage(String lang);
  List<ChildProfile> get profiles;
  Future<void> setProfiles(List<ChildProfile> list);
  String? get activeProfileId;
  Future<void> setActiveProfileId(String? id);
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
}
