import 'package:firebase_core/firebase_core.dart';

import '../models/music_preference.dart';
import 'sign_up_preferences_service.dart';
import 'user_preferences.dart';

/// Loads/saves `musicPreference` to device + `signUpPreferences/{uid}`.
class MusicPreferenceService {
  MusicPreferenceService({SignUpPreferencesService? signUpPrefs})
      : _signUpPrefs = signUpPrefs ?? SignUpPreferencesService();

  final SignUpPreferencesService _signUpPrefs;

  Future<MusicPreference> load() async {
    final results = await Future.wait([
      UserPreferences.getMusicPreference(),
      _signUpPrefs.load(),
    ]);

    var preference = results[0] as MusicPreference;
    final cloud = results[1] as Map<String, dynamic>?;

    if (cloud != null && cloud.containsKey('musicPreference')) {
      preference = MusicPreference.fromFirestore(cloud['musicPreference']);
    }

    return preference;
  }

  Future<void> save(MusicPreference preference) async {
    await UserPreferences.setMusicPreference(preference);

    if (Firebase.apps.isEmpty) return;

    try {
      await _signUpPrefs.saveMusicPreference(preference.firestoreValue);
    } catch (_) {
      // Local save succeeded; cloud is best-effort.
    }
  }
}
