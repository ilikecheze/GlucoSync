import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/music_preference.dart';

class UserPreferences {
  static const _kDefaultSessionMinutes = 'default_session_minutes';
  static const _kSessionReminders = 'session_reminders';
  static const _kHeartRateAlerts = 'heart_rate_alerts';
  static const _kHapticFeedback = 'haptic_feedback';
  static const _kMusicGenres = 'music_genres';
  static const _kMusicTempo = 'music_tempo';
  static const _kMusicBpmMin = 'music_bpm_min';
  static const _kMusicBpmMax = 'music_bpm_max';
  static const _kMusicExplicitOk = 'music_explicit_ok';
  static const _kMusicPreference = 'music_preference';
  static const _kProfileWeightKg = 'profile_weight_kg';
  static const _kProfileAgeYears = 'profile_age_years';
  static const _kProfileHeightCm = 'profile_height_cm';
  static const _kProfileSex = 'profile_sex';
  static const _kProfileRestingHr = 'profile_resting_hr';
  static const _kHealthQuestionnaireJson = 'profile_health_questionnaire_json';

  /// Keys match Firestore profile fields `healthHistory1`–`healthHistory6`, `healthHistoryFRQ`.
  static Map<String, dynamic> defaultHealthQuestionnaireMap() => {
        'healthHistory1': false,
        'healthHistory2': false,
        'healthHistory3': false,
        'healthHistory4': false,
        'healthHistory5': false,
        'healthHistory6': false,
        'healthHistoryFRQ': '',
      };

  /// Copies legacy keys from older app versions into [healthHistory1]…[healthHistoryFRQ].
  static void migrateLegacyHealthQuestionnaireKeys(Map<String, dynamic> m) {
    void copyBoolFromLegacy(String oldKey, String newKey) {
      if (!m.containsKey(oldKey)) return;
      m[newKey] = m[oldKey];
    }

    copyBoolFromLegacy('heartRhythmCondition', 'healthHistory1');
    copyBoolFromLegacy('medicationsLowerHeartRate', 'healthHistory2');
    copyBoolFromLegacy('athleticOrLowRhrBaseline', 'healthHistory3');
    copyBoolFromLegacy('diabetesAutonomicIssues', 'healthHistory4');
    copyBoolFromLegacy('symptomsWithBradycardia', 'healthHistory5');
    copyBoolFromLegacy('recentMajorHealthChange', 'healthHistory6');
    if (m.containsKey('freeTextNotes')) {
      final frq = m['healthHistoryFRQ'];
      final frqEmpty =
          frq == null || (frq is String && frq.trim().isEmpty);
      if (frqEmpty) {
        final n = m['freeTextNotes'];
        m['healthHistoryFRQ'] = n is String ? n : n?.toString() ?? '';
      }
    }
  }

  static Future<int> getDefaultSessionMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kDefaultSessionMinutes) ?? 30;
  }

  static Future<void> setDefaultSessionMinutes(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kDefaultSessionMinutes, minutes);
  }

  static Future<bool> getSessionReminders() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kSessionReminders) ?? true;
  }

  static Future<void> setSessionReminders(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSessionReminders, value);
  }

  static Future<bool> getHeartRateAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kHeartRateAlerts) ?? false;
  }

  static Future<void> setHeartRateAlerts(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHeartRateAlerts, value);
  }

  static Future<bool> getHapticFeedback() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kHapticFeedback) ?? true;
  }

  static Future<void> setHapticFeedback(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHapticFeedback, value);
  }

  static Future<List<String>> getMusicGenres() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kMusicGenres) ?? const [];
  }

  static Future<void> setMusicGenres(List<String> value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kMusicGenres, value);
  }

  /// 'slow' | 'medium' | 'fast'
  static Future<String> getMusicTempoPreference() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kMusicTempo) ?? 'medium';
  }

  static Future<void> setMusicTempoPreference(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMusicTempo, value);
  }

  static Future<int> getMusicBpmMin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kMusicBpmMin) ?? 80;
  }

  static Future<int> getMusicBpmMax() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kMusicBpmMax) ?? 140;
  }

  static Future<void> setMusicBpmRange({required int min, required int max}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kMusicBpmMin, min);
    await prefs.setInt(_kMusicBpmMax, max);
  }

  static Future<bool> getMusicExplicitOk() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kMusicExplicitOk) ?? true;
  }

  static Future<void> setMusicExplicitOk(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kMusicExplicitOk, value);
  }

  /// `normal` | `trending` — mirrors Firestore `signUpPreferences.musicPreference`.
  static Future<MusicPreference> getMusicPreference() async {
    final prefs = await SharedPreferences.getInstance();
    return MusicPreference.fromFirestore(prefs.getString(_kMusicPreference));
  }

  static Future<void> setMusicPreference(MusicPreference value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMusicPreference, value.firestoreValue);
  }

  static Future<double?> getProfileWeightKg() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_kProfileWeightKg)) return null;
    return prefs.getDouble(_kProfileWeightKg);
  }

  static Future<void> setProfileWeightKg(double? value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove(_kProfileWeightKg);
    } else {
      await prefs.setDouble(_kProfileWeightKg, value);
    }
  }

  static Future<int?> getProfileAgeYears() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_kProfileAgeYears)) return null;
    return prefs.getInt(_kProfileAgeYears);
  }

  static Future<void> setProfileAgeYears(int? value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove(_kProfileAgeYears);
    } else {
      await prefs.setInt(_kProfileAgeYears, value);
    }
  }

  static Future<double?> getProfileHeightCm() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_kProfileHeightCm)) return null;
    return prefs.getDouble(_kProfileHeightCm);
  }

  static Future<void> setProfileHeightCm(double? value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove(_kProfileHeightCm);
    } else {
      await prefs.setDouble(_kProfileHeightCm, value);
    }
  }

  /// One of: female, male, other, unspecified
  static Future<String> getProfileSex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kProfileSex) ?? 'unspecified';
  }

  static Future<void> setProfileSex(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfileSex, value);
  }

  static Future<int?> getProfileRestingHeartRate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_kProfileRestingHr)) return null;
    return prefs.getInt(_kProfileRestingHr);
  }

  static Future<void> setProfileRestingHeartRate(int? value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove(_kProfileRestingHr);
    } else {
      await prefs.setInt(_kProfileRestingHr, value);
    }
  }

  static Future<Map<String, dynamic>> getHealthQuestionnaireMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kHealthQuestionnaireJson);
    final base = Map<String, dynamic>.from(defaultHealthQuestionnaireMap());
    if (raw == null || raw.isEmpty) return base;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        for (final e in decoded.entries) {
          if (e.key is String) base[e.key as String] = e.value;
        }
      }
    } catch (_) {}
    migrateLegacyHealthQuestionnaireKeys(base);
    return base;
  }

  static Future<void> setHealthQuestionnaireMap(Map<String, dynamic> value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kHealthQuestionnaireJson, jsonEncode(value));
  }
}

