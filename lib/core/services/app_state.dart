import 'package:material_ui/material_ui.dart';

import '../i18n/strings.dart';
import '../models/child_profile.dart';
import 'audio_service.dart';
import 'mic_listener.dart';
import 'storage_service.dart';

/// App-wide state: language, profiles and services.
class AppState extends ChangeNotifier {
  AppState({required this.storage, required this.audio, required this.micFactory, DateTime Function()? clock})
      : clock = clock ?? DateTime.now,
        _lang = storage.language,
        _profiles = storage.profiles {
    final id = storage.activeProfileId;
    _active = _profiles.where((p) => p.id == id).firstOrNull ?? _profiles.firstOrNull;
    audio.setLanguage(_lang);
  }

  final AppStorage storage;
  final AudioService audio;
  final MicListener Function() micFactory;
  final DateTime Function() clock;

  String _lang;
  List<ChildProfile> _profiles;
  ChildProfile? _active;

  /// Free plan: 1 child profile (dossier 1.3). Family Pass: up to 3.
  static const int freeProfileLimit = 1;

  String get lang => _lang;
  S get s => S(_lang);
  List<ChildProfile> get profiles => List.unmodifiable(_profiles);
  ChildProfile? get active => _active;
  bool get canAddProfile => _profiles.length < freeProfileLimit;

  Future<void> toggleLanguage() async {
    _lang = _lang == 'en' ? 'ms' : 'en';
    audio.setLanguage(_lang);
    notifyListeners();
    await storage.setLanguage(_lang);
  }

  Future<void> addProfile(String nickname, int year, int month) async {
    final p = ChildProfile(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      nickname: nickname.trim(),
      birthYear: year,
      birthMonth: month,
    );
    _profiles = [..._profiles, p];
    _active = p;
    notifyListeners();
    await storage.setProfiles(_profiles);
    await storage.setActiveProfileId(p.id);
  }

  Future<void> deleteProfile(String id) async {
    _profiles = _profiles.where((p) => p.id != id).toList();
    if (_active?.id == id) _active = _profiles.firstOrNull;
    notifyListeners();
    await storage.setProfiles(_profiles);
    await storage.setActiveProfileId(_active?.id);
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
