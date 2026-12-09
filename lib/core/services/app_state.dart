import 'package:material_ui/material_ui.dart';

import '../i18n/strings.dart';
import '../models/activities.dart';
import '../models/age_band.dart';
import '../models/child_profile.dart';
import '../models/rewards.dart';
import 'audio_service.dart';
import 'mic_listener.dart';
import 'storage_service.dart';

/// App-wide state: language, sign-in, chosen child, tokens and services.
class AppState extends ChangeNotifier {
  AppState({required this.storage, required this.audio, required this.micFactory, DateTime Function()? clock})
      : clock = clock ?? DateTime.now,
        _lang = storage.language,
        _profiles = storage.profiles {
    audio.setLanguage(_lang);
  }

  final AppStorage storage;
  final AudioService audio;
  final MicListener Function() micFactory;
  final DateTime Function() clock;

  String _lang;
  List<ChildProfile> _profiles;
  ChildProfile? _active;
  bool _signedIn = false;

  /// Beta 1: up to 3 child profiles so families can test with siblings.
  /// The dossier's free plan (1 profile) returns with the Family Pass work.
  static const int profileLimit = 3;

  String get lang => _lang;
  S get s => S(_lang);
  List<ChildProfile> get profiles => List.unmodifiable(_profiles);

  /// The child playing now. Null until a child is picked after signing in.
  ChildProfile? get active => _active;
  bool get signedIn => _signedIn;
  bool get canAddProfile => _profiles.length < profileLimit;
  String? get lastChildId => storage.activeProfileId;

  int get activeMonths => _active?.ageInMonths(clock()) ?? 0;
  AgeBand get band => AgeBand.of(activeMonths);
  RewardBook get rewards => _active == null ? RewardBook() : storage.rewardsOf(_active!.id);

  /// Beta 1 has no accounts: signing in only opens the app on this phone.
  void signIn() {
    _signedIn = true;
    notifyListeners();
  }

  void signOut() {
    _signedIn = false;
    _active = null;
    notifyListeners();
  }

  Future<void> choose(ChildProfile p) async {
    _active = p;
    notifyListeners();
    await storage.setActiveProfileId(p.id);
  }

  /// Back to the "who is playing" screen.
  void switchChild() {
    _active = null;
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    _lang = _lang == 'en' ? 'ms' : 'en';
    audio.setLanguage(_lang);
    notifyListeners();
    await storage.setLanguage(_lang);
  }

  Future<void> addProfile(String nickname, int year, int month, {int avatar = 0}) async {
    final p = ChildProfile(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      nickname: nickname.trim(),
      birthYear: year,
      birthMonth: month,
      avatar: avatar,
    );
    _profiles = [..._profiles, p];
    notifyListeners();
    await storage.setProfiles(_profiles);
  }

  Future<void> deleteProfile(String id) async {
    _profiles = _profiles.where((p) => p.id != id).toList();
    if (_active?.id == id) _active = null;
    notifyListeners();
    await storage.setProfiles(_profiles);
    await storage.setRewards(id, RewardBook());
  }

  /// Gives the active child the activity's token. Returns a milestone token
  /// if this one completes a milestone.
  Future<Milestone?> awardToken(Activity a) async {
    final child = _active;
    if (child == null) return null;
    final book = storage.rewardsOf(child.id);
    final m = book.add(a.id);
    await storage.setRewards(child.id, book);
    notifyListeners();
    return m;
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
