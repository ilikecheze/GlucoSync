import 'package:firebase_core/firebase_core.dart';

import '../models/entrainment_preferences.dart';
import 'sign_up_preferences_service.dart';
import 'user_preferences.dart';

/// Loads and saves entrainment settings to [UserPreferences] (device) and
/// optionally Firestore. The chat AI reads these via [UserMusicContextService].
class EntrainmentPreferencesService {
  EntrainmentPreferencesService({SignUpPreferencesService? signUpPrefs})
      : _signUpPrefs = signUpPrefs ?? SignUpPreferencesService();

  final SignUpPreferencesService _signUpPrefs;

  /// Reads local storage first; merges cloud `entrainmentLength` when present.
  Future<EntrainmentPreferences> load() async {
    final results = await Future.wait([
      UserPreferences.getDefaultSessionMinutes(),
      UserPreferences.getSessionReminders(),
      UserPreferences.getHeartRateAlerts(),
      UserPreferences.getHapticFeedback(),
      _signUpPrefs.load(),
    ]);

    var sessionMinutes = results[0] as int;
    final sessionReminders = results[1] as bool;
    final heartRateAlerts = results[2] as bool;
    final hapticFeedback = results[3] as bool;
    final cloud = results[4] as Map<String, dynamic>?;

    if (cloud != null) {
      final cloudMinutes = cloud['entrainmentLength'];
      if (cloudMinutes is int) sessionMinutes = cloudMinutes;
      return EntrainmentPreferences(
        sessionMinutes: sessionMinutes,
        sessionReminders: _readBool(cloud['sessionReminders']) ?? sessionReminders,
        heartRateAlerts: _readBool(cloud['heartRateAlerts']) ?? heartRateAlerts,
        hapticFeedback: _readBool(cloud['hapticFeedback']) ?? hapticFeedback,
      );
    }

    return EntrainmentPreferences(
      sessionMinutes: sessionMinutes,
      sessionReminders: sessionReminders,
      heartRateAlerts: heartRateAlerts,
      hapticFeedback: hapticFeedback,
    );
  }

  /// Persists locally (always) and syncs to Firestore when Firebase is available.
  Future<void> save(EntrainmentPreferences prefs) async {
    await Future.wait([
      UserPreferences.setDefaultSessionMinutes(prefs.sessionMinutes),
      UserPreferences.setSessionReminders(prefs.sessionReminders),
      UserPreferences.setHeartRateAlerts(prefs.heartRateAlerts),
      UserPreferences.setHapticFeedback(prefs.hapticFeedback),
    ]);

    if (Firebase.apps.isEmpty) return;

    try {
      await _signUpPrefs.save(
        entrainmentLength: prefs.sessionMinutes,
        hapticFeedback: prefs.hapticFeedback,
        heartRateAlerts: prefs.heartRateAlerts,
        sessionReminders: prefs.sessionReminders,
      );
    } catch (_) {
      // Local save succeeded; cloud is best-effort from Settings.
    }
  }

  static bool? _readBool(dynamic v) {
    if (v is bool) return v;
    return null;
  }
}
