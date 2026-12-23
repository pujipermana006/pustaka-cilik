import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/child_profile.dart';
import '../models/phonics_curriculum.dart';
import '../services/speech_service.dart';
import 'adventure_book.dart';

enum StorageStatus { loading, ready, error }

class AppController extends ChangeNotifier {
  AppController({required this.speech, this.injectedPrefs});

  static const _profilesKey = 'pustaka_cilik.profiles.v1';
  static const _activeProfileIdKey = 'pustaka_cilik.active_profile_id.v1';
  static const _themeModeKey = 'pustaka_cilik.theme_mode.v1';
  static const _soundEnabledKey = 'pustaka_cilik.sound_enabled.v1';

  final SpeechService speech;
  final SharedPreferences? injectedPrefs;
  SharedPreferences? _prefs;

  final _books = <String, AdventureBook>{};
  AdventureBook bookFor(String id) =>
      _books.putIfAbsent(id, () => AdventureBook(id, _prefs));
  AdventureBook get book => bookFor(_activeProfileId ?? 'guest');
  Future<void> reward(String activity, {String? skill}) =>
      book.finish(activity, skill: skill);

  StorageStatus _status = StorageStatus.loading;
  String? _errorMessage;
  ThemeMode _themeMode = ThemeMode.light;
  bool _soundEnabled = true;
  bool _foreground = true;

  void setForeground(bool active) {
    if (_foreground == active) return;
    _foreground = active;
    speech.setSoundEnabled(_foreground && _soundEnabled);
  }

  List<ChildProfile> _profiles = const [];
  String? _activeProfileId;

  StorageStatus get status => _status;
  String? get errorMessage => _errorMessage;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get soundEnabled => _soundEnabled;
  List<ChildProfile> get profiles => List.unmodifiable(_profiles);

  ChildProfile? get activeProfile {
    if (_activeProfileId == null) return null;
    for (final profile in _profiles) {
      if (profile.id == _activeProfileId) return profile;
    }
    return null;
  }

  Future<void> loadFromDevice({bool simulateError = false}) async {
    _status = StorageStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      if (simulateError) {
        throw Exception('Penyimpanan lokal sedang tidak dapat diakses.');
      }
      _prefs = injectedPrefs ?? await SharedPreferences.getInstance();

      final savedTheme = _prefs!.getString(_themeModeKey);
      if (savedTheme == 'dark') {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.light;
      }

      _soundEnabled = _prefs!.getBool(_soundEnabledKey) ?? true;
      speech.setSoundEnabled(_foreground && _soundEnabled);

      final rawProfiles = _prefs!.getString(_profilesKey);
      if (rawProfiles != null && rawProfiles.trim().isNotEmpty) {
        _profiles = ChildProfile.decodeList(rawProfiles);
      } else {
        _profiles = const [];
      }

      final savedActiveId = _prefs!.getString(_activeProfileIdKey);
      if (savedActiveId != null &&
          _profiles.any((profile) => profile.id == savedActiveId)) {
        _activeProfileId = savedActiveId;
      } else {
        _activeProfileId = null;
      }

      _status = StorageStatus.ready;
    } catch (error) {
      _status = StorageStatus.error;
      _errorMessage =
          'Data belajar di perangkat belum berhasil dimuat ($error). Kamu bisa mencoba muat ulang atau lanjut dalam sesi sementara.';
    }
    notifyListeners();
  }

  void continueInMemorySession() {
    _status = StorageStatus.ready;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> toggleThemeMode() async {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    notifyListeners();
    await _prefs?.setString(
      _themeModeKey,
      _themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    speech.setSoundEnabled(_foreground && _soundEnabled);
    notifyListeners();
    await _prefs?.setBool(_soundEnabledKey, _soundEnabled);
  }

  Future<ChildProfile> createProfile({
    required String name,
    required String ageBand,
  }) async {
    final trimmed = name.trim();
    final initial = trimmed.isNotEmpty
        ? trimmed.characters.first.toUpperCase()
        : 'A';
    final profile = ChildProfile(
      id: 'anak_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      ageBand: ageBand,
      badgeInitial: initial,
      completedLessonIds: const [],
      reviewItemIds: const [],
      masteredStreaks: const {},
      recentSessions: const [],
    );
    _profiles = [..._profiles, profile];
    _activeProfileId = profile.id;
    notifyListeners();
    await _persistProfiles();
    return profile;
  }

  Future<void> selectProfile(String? profileId) async {
    _activeProfileId = profileId;
    notifyListeners();
    if (profileId == null) {
      await _prefs?.remove(_activeProfileIdKey);
    } else {
      await _prefs?.setString(_activeProfileIdKey, profileId);
    }
  }

  Future<void> deleteProfile(String profileId) async {
    final removed = bookFor(profileId);
    _books.remove(profileId);
    await _prefs?.remove(removed.key);
    _profiles = _profiles.where((p) => p.id != profileId).toList();
    if (_activeProfileId == profileId) {
      _activeProfileId = _profiles.isNotEmpty ? _profiles.first.id : null;
    }
    notifyListeners();
    await _persistProfiles();
  }

  Future<void> resetProfileProgress(String profileId) async {
    await bookFor(profileId).reset();
    _profiles = _profiles.map((profile) {
      if (profile.id != profileId) return profile;
      return profile.copyWith(
        completedLessonIds: const [],
        reviewItemIds: const [],
        masteredStreaks: const {},
        recentSessions: const [],
      );
    }).toList();
    notifyListeners();
    await _persistProfiles();
  }

  Future<void> recordLessonOutcome({
    required String lessonId,
    required String lessonTitle,
    required Set<String> allPracticedItemIds,
    required Set<String> neededHelpItemIds,
    bool isSmartReview = false,
  }) async {
    final current = activeProfile;
    if (current == null) return;

    final rewardSave = reward(
      isSmartReview ? "review" : "reading",
      skill: "baca",
    );
    final updatedCompleted = Set<String>.from(current.completedLessonIds);
    if (!isSmartReview && lessonId.isNotEmpty) {
      updatedCompleted.add(lessonId);
    }

    final updatedReview = Set<String>.from(current.reviewItemIds);
    final updatedStreaks = Map<String, int>.from(current.masteredStreaks);

    for (final itemId in allPracticedItemIds) {
      if (neededHelpItemIds.contains(itemId)) {
        updatedReview.add(itemId);
        updatedStreaks[itemId] = 0;
      } else {
        final nextStreak = (updatedStreaks[itemId] ?? 0) + 1;
        updatedStreaks[itemId] = nextStreak;
        // Two clean recalls in review (or immediate recall when reviewing) graduate the item.
        if (isSmartReview || nextStreak >= 2) {
          updatedReview.remove(itemId);
        }
      }
    }

    final firstTryCount = allPracticedItemIds.length - neededHelpItemIds.length;
    final record = SessionRecord(
      lessonTitle: lessonTitle,
      completedAtIso: DateTime.now().toIso8601String(),
      firstTryCount: firstTryCount < 0 ? 0 : firstTryCount,
      totalItems: allPracticedItemIds.length,
    );

    final updatedSessions = [
      record,
      ...current.recentSessions,
    ].take(8).toList();

    final updatedProfile = current.copyWith(
      completedLessonIds: updatedCompleted.toList(),
      reviewItemIds: updatedReview.toList(),
      masteredStreaks: updatedStreaks,
      recentSessions: updatedSessions,
    );

    _profiles = _profiles
        .map((p) => p.id == updatedProfile.id ? updatedProfile : p)
        .toList();
    notifyListeners();
    await Future.wait([rewardSave, _persistProfiles()]);
  }

  PhonicsLesson buildNextRecommendedLesson(ChildProfile profile) {
    for (final island in NusantaraCurriculum.islands) {
      for (final lesson in island.lessons) {
        if (!profile.completedLessonIds.contains(lesson.id)) {
          return lesson;
        }
      }
    }
    return NusantaraCurriculum.islands.last.lessons.last;
  }

  List<PhonicsItem> getReviewItems(ChildProfile profile) {
    final items = <PhonicsItem>[];
    for (final id in profile.reviewItemIds) {
      final item = NusantaraCurriculum.findItemById(id);
      if (item != null) {
        items.add(item);
      }
    }
    return items;
  }

  Future<void> _persistProfiles() async {
    if (_prefs == null) return;
    await _prefs!.setString(_profilesKey, ChildProfile.encodeList(_profiles));
    if (_activeProfileId != null) {
      await _prefs!.setString(_activeProfileIdKey, _activeProfileId!);
    } else {
      await _prefs!.remove(_activeProfileIdKey);
    }
  }
}
