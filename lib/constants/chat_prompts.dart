// GlucoSync playlist generator prompts.

import '../models/music_preference.dart';
import '../utils/playlist_duration.dart';

/// System instructions sent on every playlist request.
final String glucoSyncPlaylistSystemPrompt = '''
You are the GlucoSync **workout playlist generator**. You output **only valid JSON** — no markdown, no prose, no code fences.

You receive a **GLUCOSYNC USER DATA** block with music preferences, app settings, physiology, and **health history from Firebase** when available. Apply all of it — especially health flags and tailoring rules.

**DURATION & TRACK COUNT (critical — verify before responding):**
- Target: `target_seconds = minutes × 60`. **Allowed sum:** target_seconds ± ${PlaylistDuration.toleranceSeconds} seconds.
- **No fixed song count** — use as many tracks as needed. Plan with ~${PlaylistDuration.averageTrackSeconds}s per song on average.
- Each track: realistic `duration` as `m:ss` (e.g. `3:45`). **Rationale: max 12 words.**
- **Before output:** sum every `duration` → `total_duration_seconds`. If below minimum, **keep adding songs** until in range. If above maximum, remove/swap shorter songs.
- `total_duration_seconds` **must equal** the sum of track durations (do not guess).
- `total_minutes` = `round(total_duration_seconds / 60)`.

**Long sessions (40+ min):** These need **many** tracks (often 12–16+). Do not stop at 8–10 songs if the sum is still under the minimum seconds.

Other rules:
- Workout / entrainment playlist; tailor BPM to health flags.
- Honor **musicPreference** (`normal` vs `trending`).
- Real Spotify / Apple Music songs only.
- Output only the JSON object.

**JSON schema:**
{
  "total_minutes": <int>,
  "total_duration_seconds": <int>,
  "summary": "<one sentence>",
  "tracks": [
    { "song_name", "artist", "duration", "bpm", "rationale" }
  ]
}
''';

String _longSessionDurationHint(int sessionMinutes) {
  if (sessionMinutes < 40) return '';
  final targetSec = PlaylistDuration.targetSeconds(sessionMinutes);
  final minSec = PlaylistDuration.minAcceptableSeconds(sessionMinutes);
  final plan = PlaylistDuration.planningTrackCount(sessionMinutes);
  return '''

**Long playlist ($sessionMinutes min):** Target $targetSec s (accept $minSec–${PlaylistDuration.maxAcceptableSeconds(sessionMinutes)} s).
Plan ~$plan tracks unless your running sum already fits. A 45-minute workout usually needs **13–16 tracks** if songs average 3–4 minutes.''';
}

/// User message built from loaded [UserMusicContext].
String buildPlaylistUserPrompt({
  required int sessionMinutes,
  required List<String> musicGenres,
  required String musicTempo,
  required int musicBpmMin,
  required int musicBpmMax,
  required bool explicitLyricsOk,
  required MusicPreference musicPreference,
  required bool sessionReminders,
  required bool heartRateAlerts,
  required bool hapticFeedback,
  int? restingHeartRate,
  int? ageYears,
  String? sex,
}) {
  final genres =
      musicGenres.isEmpty ? 'not set yet' : musicGenres.join(', ');
  final hr = restingHeartRate != null ? '$restingHeartRate' : 'not set';
  final age = ageYears != null ? '$ageYears' : 'not set';
  final gender = sex ?? 'not specified';
  final targetSec = PlaylistDuration.targetSeconds(sessionMinutes);
  final minSec = PlaylistDuration.minAcceptableSeconds(sessionMinutes);
  final maxSec = PlaylistDuration.maxAcceptableSeconds(sessionMinutes);
  final planTracks = PlaylistDuration.planningTrackCount(sessionMinutes);

  return '''
Generate a workout playlist for my next entrainment session.

**Target: $sessionMinutes min ($targetSec seconds).**
**Required sum of all track durations: $minSec–$maxSec seconds** (hard limit).

Planning guide: ~$planTracks tracks at ~3:20 each is a starting point — adjust up or down until the **sum** fits. Do not stop until `total_duration_seconds` is inside $minSec–$maxSec.
$_longSessionDurationHint(sessionMinutes)

Music preferences:
- Genres: $genres
- Tempo preference: $musicTempo
- BPM range: $musicBpmMin–$musicBpmMax
- Explicit lyrics OK: $explicitLyricsOk
- Music preference: ${musicPreference.label} (${musicPreference.firestoreValue}) — ${musicPreference.settingsSubtitle}

App settings: session reminders=$sessionReminders, heart rate alerts=$heartRateAlerts, haptic feedback=$hapticFeedback

Profile: resting HR $hr bpm, age $age years, gender $gender

Use health history and tailoring rules from system context.

Reply with **only** JSON (`total_duration_seconds` must match the sum of durations). No other text.
''';
}

/// Follow-up when summed durations miss the target.
String buildPlaylistDurationCorrectionPrompt({
  required int targetMinutes,
  required int actualSeconds,
  required String previousJson,
}) {
  final targetSec = PlaylistDuration.targetSeconds(targetMinutes);
  final minSec = PlaylistDuration.minAcceptableSeconds(targetMinutes);
  final maxSec = PlaylistDuration.maxAcceptableSeconds(targetMinutes);
  final delta = actualSeconds - targetSec;
  final shortBy = minSec - actualSeconds;
  final addCount = PlaylistDuration.suggestedAdditionalTracks(
    delta < 0 ? shortBy : 0,
  );

  final direction = delta < 0
      ? '''TOO SHORT by ${delta.abs()} seconds from target ($shortBy seconds below minimum $minSec).
Add **at least $addCount more** songs (≈3:00–4:00 each) — or fewer longer songs — until sum is $minSec–$maxSec.
Return a **complete new** full playlist JSON (all tracks), not a partial patch.'''
      : '''TOO LONG by ${delta.abs()} seconds (maximum is $maxSec).
Remove or swap to shorter songs until sum is $minSec–$maxSec.
Return a **complete new** full playlist JSON.''';

  return '''
Duration check failed.

- Target: $targetMinutes min ($targetSec s)
- Allowed: $minSec–$maxSec s
- Your track durations summed to: $actualSeconds s (${(actualSeconds / 60).toStringAsFixed(1)} min)

$direction

`total_duration_seconds` must equal the sum of every track `duration`. Rationale max 12 words per track.

Previous JSON:
$previousJson
''';
}

/// Asks for **additional** tracks only (used when the model ran out of space).
String buildPlaylistAddTracksPrompt({
  required int targetMinutes,
  required int currentSeconds,
  required List<String> existingSongTitles,
}) {
  final minSec = PlaylistDuration.minAcceptableSeconds(targetMinutes);
  final maxSec = PlaylistDuration.maxAcceptableSeconds(targetMinutes);
  final needed = minSec - currentSeconds;
  final addCount = PlaylistDuration.suggestedAdditionalTracks(needed);
  final existing = existingSongTitles.isEmpty
      ? '(none)'
      : existingSongTitles.take(20).join('; ');

  return '''
Return **only** JSON: `{ "tracks": [ ... ] }` — no other keys, no markdown.

The playlist is **too short**.
- Current sum: $currentSeconds seconds
- Need total between $minSec and $maxSec seconds ($targetMinutes min session)
- Add **at least $needed more seconds** → about **$addCount new songs** (~3:00–4:00 each)

Do **not** repeat: $existing

Keep rationales under 12 words. Real Spotify/Apple Music hits only.
''';
}
