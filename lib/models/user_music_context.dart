import 'music_preference.dart';
import 'user_health_history.dart';

/// Snapshot of GlucoSync user data passed into the chat assistant on every request.
class UserMusicContext {
  const UserMusicContext({
    required this.defaultSessionMinutes,
    required this.musicGenres,
    required this.musicTempo,
    required this.musicBpmMin,
    required this.musicBpmMax,
    required this.explicitLyricsOk,
    required this.musicPreference,
    required this.sessionReminders,
    required this.heartRateAlerts,
    required this.hapticFeedback,
    required this.healthHistory,
    this.healthHistoryFromFirestore = false,
    this.restingHeartRate,
    this.ageYears,
    this.weightKg,
    this.heightCm,
    this.sex,
    this.catalogTracks = const [],
  });

  final int defaultSessionMinutes;
  final List<String> musicGenres;
  final String musicTempo;
  final int musicBpmMin;
  final int musicBpmMax;
  final bool explicitLyricsOk;

  final MusicPreference musicPreference;

  final bool sessionReminders;
  final bool heartRateAlerts;
  final bool hapticFeedback;

  final UserHealthHistory healthHistory;

  /// True when health questionnaire was loaded from `profileData/{uid}` in Firestore.
  final bool healthHistoryFromFirestore;

  final int? restingHeartRate;
  final int? ageYears;
  final double? weightKg;
  final double? heightCm;
  final String? sex;

  final List<CatalogTrackSummary> catalogTracks;

  /// Saved default session length (Settings / onboarding / cloud merge).
  int get targetPlaylistMinutes => defaultSessionMinutes;

  /// Injected as a separate system message on **every** chat API call (not only the user prompt).
  String toPromptSection() {
    final buffer = StringBuffer()
      ..writeln('=== GLUCOSYNC USER DATA (always apply — do not ignore) ===')
      ..writeln()
      ..writeln('MUSIC PREFERENCES:')
      ..writeln(
        '- Default session / playlist length: $targetPlaylistMinutes minutes '
        '(${targetPlaylistMinutes * 60} seconds; sum track durations within ±90 sec; '
        'use as many or few songs as needed — no fixed track count)',
      )
      ..writeln(
        '- Genres: ${musicGenres.isEmpty ? "not set" : musicGenres.join(", ")}',
      )
      ..writeln('- Tempo preference: $musicTempo')
      ..writeln('- Preferred BPM range: $musicBpmMin–$musicBpmMax')
      ..writeln('- Explicit lyrics OK: $explicitLyricsOk')
      ..writeln(
        '- Music preference (Firebase signUpPreferences.musicPreference): '
        '${musicPreference.firestoreValue} (${musicPreference.label})',
      )
      ..writeln('- ${musicPreference.playlistSelectionRule}')
      ..writeln()
      ..writeln('APP SETTINGS:')
      ..writeln('- Session reminders enabled: $sessionReminders')
      ..writeln('- Heart rate alerts enabled: $heartRateAlerts')
      ..writeln('- Haptic feedback enabled: $hapticFeedback')
      ..writeln()
      ..writeln('PHYSIOLOGY PROFILE:');

    if (restingHeartRate != null) {
      buffer.writeln('- Resting heart rate: $restingHeartRate bpm');
    } else {
      buffer.writeln('- Resting heart rate: not set');
    }
    if (ageYears != null) buffer.writeln('- Age: $ageYears years');
    if (weightKg != null) buffer.writeln('- Weight: $weightKg kg');
    if (heightCm != null) buffer.writeln('- Height: $heightCm cm');
    if (sex != null && sex != 'unspecified') buffer.writeln('- Gender: $sex');

    buffer
      ..writeln()
      ..writeln(
        healthHistoryFromFirestore
            ? 'HEALTH HISTORY (from Firebase profile — apply strictly):'
            : 'HEALTH HISTORY (from device profile — apply strictly):',
      );
    if (healthHistory.isEmpty) {
      buffer.writeln('- No health flags or notes on file.');
    } else {
      for (final line in healthHistory.toSummaryLines()) {
        buffer.writeln('- $line');
      }
    }

    final hints = healthHistory.tailoringHints();
    if (hints.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('TAILORING RULES (must follow for playlists & BPM advice):');
      for (final h in hints) {
        buffer.writeln('- $h');
      }
    }

    buffer
      ..writeln()
      ..writeln(
        'When replying, briefly tie recommendations to this data (genres, BPM range, resting HR, and any health flags). '
        'Adjust target BPM and song energy to match — do not give generic advice that ignores these fields.',
      )
      ..writeln()
      ..writeln(
        'STREAMING: Follow the musicPreference song-pick rule above. '
        'Ignore demo catalog titles.',
      );

    if (catalogTracks.isNotEmpty) {
      buffer.writeln('BPM/genre reference from survey (pick real streaming hits, not demo names):');
      for (final t in catalogTracks.take(5)) {
        buffer.writeln('- ~${t.bpm} BPM, ${t.genres}');
      }
    }

    return buffer.toString().trim();
  }
}

class CatalogTrackSummary {
  const CatalogTrackSummary({
    required this.title,
    required this.artist,
    required this.bpm,
    required this.durationLabel,
    required this.genres,
  });

  final String title;
  final String artist;
  final int bpm;
  final String durationLabel;
  final String genres;
}
