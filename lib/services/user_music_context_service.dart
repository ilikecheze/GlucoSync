import '../mock/mock_music_database.dart';
import '../models/entrainment_preferences.dart';
import '../models/music_preference.dart';
import '../models/user_health_history.dart';
import '../models/user_music_context.dart';
import 'entrainment_preferences_service.dart';
import 'music_preference_service.dart';
import 'user_preferences.dart';
import 'user_profile_firestore_service.dart';

/// Loads local and Firebase user data for personalized playlist generation.
class UserMusicContextService {
  UserMusicContextService({
    MockMusicDatabase? musicDb,
    EntrainmentPreferencesService? entrainmentPrefs,
    MusicPreferenceService? musicPreferenceService,
    UserProfileFirestoreService? profileFirestore,
  })  : _musicDb = musicDb ?? MockMusicDatabase(seed: 42),
        _entrainmentPrefs =
            entrainmentPrefs ?? EntrainmentPreferencesService(),
        _musicPreferenceService =
            musicPreferenceService ?? MusicPreferenceService(),
        _profileFirestore =
            profileFirestore ?? UserProfileFirestoreService();

  final MockMusicDatabase _musicDb;
  final EntrainmentPreferencesService _entrainmentPrefs;
  final MusicPreferenceService _musicPreferenceService;
  final UserProfileFirestoreService _profileFirestore;

  static final _surveyGenreToMockId = <String, String>{
    'Pop': 'pop',
    'Hip Hop': 'hiphop',
    'EDM': 'edm',
    'Rock': 'rock',
    'Lo-Fi': 'lofi',
    'Jazz': 'jazz',
    'Classical': 'jazz',
    'R&B': 'pop',
    'Country': 'rock',
    'Indie': 'rock',
    'Metal': 'rock',
    'Reggaeton': 'hiphop',
  };

  Future<UserMusicContext> load() async {
    final results = await Future.wait([
      _entrainmentPrefs.load(),
      _musicPreferenceService.load(),
      UserPreferences.getMusicGenres(),
      UserPreferences.getMusicTempoPreference(),
      UserPreferences.getMusicBpmMin(),
      UserPreferences.getMusicBpmMax(),
      UserPreferences.getMusicExplicitOk(),
      UserPreferences.getHealthQuestionnaireMap(),
      UserPreferences.getProfileRestingHeartRate(),
      UserPreferences.getProfileAgeYears(),
      UserPreferences.getProfileWeightKg(),
      UserPreferences.getProfileHeightCm(),
      UserPreferences.getProfileSex(),
      _profileFirestore.load(),
    ]);

    final entrainment = results[0] as EntrainmentPreferences;
    final musicPreference = results[1] as MusicPreference;
    final musicGenres = results[2] as List<String>;
    final musicTempo = results[3] as String;
    final musicBpmMin = results[4] as int;
    final musicBpmMax = results[5] as int;
    final explicitLyricsOk = results[6] as bool;
    var healthMap = results[7] as Map<String, dynamic>;
    var restingHeartRate = results[8] as int?;
    var ageYears = results[9] as int?;
    var weightKg = results[10] as double?;
    var heightCm = results[11] as double?;
    var sex = results[12] as String;
    final cloudProfile = results[13] as Map<String, dynamic>?;

    var healthHistoryFromFirestore = false;
    if (cloudProfile != null) {
      healthMap = UserProfileFirestoreService.healthQuestionnaireFromProfileDoc(
        cloudProfile,
      );
      healthHistoryFromFirestore = true;

      restingHeartRate =
          UserProfileFirestoreService.readInt(cloudProfile['restingHeartRate']) ??
              restingHeartRate;
      ageYears =
          UserProfileFirestoreService.readInt(cloudProfile['ageYrs']) ?? ageYears;
      weightKg =
          UserProfileFirestoreService.readDouble(cloudProfile['weightKg']) ??
              weightKg;
      heightCm =
          UserProfileFirestoreService.readDouble(cloudProfile['heightCm']) ??
              heightCm;
      final gender = cloudProfile['gender'];
      if (gender is String && gender.isNotEmpty) {
        sex = gender;
      }
    }

    final healthHistory = UserHealthHistory.fromMap(healthMap);

    final catalogTracks = _buildCatalogSummaries(
      musicGenres: musicGenres,
      musicBpmMin: musicBpmMin,
      musicBpmMax: musicBpmMax,
      musicTempo: musicTempo,
    );

    return UserMusicContext(
      defaultSessionMinutes: entrainment.sessionMinutes,
      musicGenres: musicGenres,
      musicTempo: musicTempo,
      musicBpmMin: musicBpmMin,
      musicBpmMax: musicBpmMax,
      explicitLyricsOk: explicitLyricsOk,
      musicPreference: musicPreference,
      sessionReminders: entrainment.sessionReminders,
      heartRateAlerts: entrainment.heartRateAlerts,
      hapticFeedback: entrainment.hapticFeedback,
      healthHistory: healthHistory,
      healthHistoryFromFirestore: healthHistoryFromFirestore,
      restingHeartRate: restingHeartRate,
      ageYears: ageYears,
      weightKg: weightKg,
      heightCm: heightCm,
      sex: sex == 'unspecified' ? null : sex,
      catalogTracks: catalogTracks,
    );
  }

  List<CatalogTrackSummary> _buildCatalogSummaries({
    required List<String> musicGenres,
    required int musicBpmMin,
    required int musicBpmMax,
    required String musicTempo,
  }) {
    final mockGenreIds = musicGenres
        .map((g) => _surveyGenreToMockId[g])
        .whereType<String>()
        .toSet();

    final targetBpm = _tempoToTargetBpm(musicTempo, musicBpmMin, musicBpmMax);

    var pool = _musicDb.tracks;
    if (mockGenreIds.isNotEmpty) {
      pool = pool
          .where((t) {
            final artist = _musicDb.artistById(t.artistId);
            return artist.genreIds.any(mockGenreIds.contains);
          })
          .toList();
      if (pool.isEmpty) pool = _musicDb.tracks;
    }

    pool = [...pool]
      ..sort(
        (a, b) =>
            (a.bpm - targetBpm).abs().compareTo((b.bpm - targetBpm).abs()),
      );

    return pool.map((t) {
      final artist = _musicDb.artistById(t.artistId);
      final genreNames = artist.genreIds
          .map((id) => _musicDb.genreById(id).name)
          .join(', ');
      return CatalogTrackSummary(
        title: t.title,
        artist: artist.name,
        bpm: t.bpm,
        durationLabel: _formatDuration(t.durationMs),
        genres: genreNames,
      );
    }).toList();
  }

  static int _tempoToTargetBpm(String tempo, int min, int max) {
    return switch (tempo) {
      'slow' => ((min + max) / 2).round().clamp(min, max) - 15,
      'fast' => ((min + max) / 2).round().clamp(min, max) + 15,
      _ => ((min + max) / 2).round(),
    };
  }

  static String _formatDuration(int? durationMs) {
    if (durationMs == null) return '?';
    final totalSec = durationMs ~/ 1000;
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
