import '../models/playlist_track.dart';

/// Parses and validates playlist track durations against a session target.
class PlaylistDuration {
  PlaylistDuration._();

  /// ±1 min 30 sec from target session length.
  static const toleranceSeconds = 90;

  /// Typical pop track length for planning (~3:20).
  static const averageTrackSeconds = 200;

  /// Parses `m:ss`, `mm:ss`, and common variants.
  static int? parseToSeconds(String duration) {
    final t = duration.trim().toLowerCase();
    if (t.isEmpty) return null;

    final colon = RegExp(r'^(\d+)\s*:\s*(\d{1,2})(?:\s*(?:min)?)?$');
    final colonMatch = colon.firstMatch(t);
    if (colonMatch != null) {
      final minutes = int.tryParse(colonMatch.group(1)!);
      final seconds = int.tryParse(colonMatch.group(2)!);
      if (minutes != null && seconds != null) {
        return minutes * 60 + seconds;
      }
    }

    final minSec = RegExp(
      r'^(\d+)\s*m(?:in(?:ute)?s?)?\s*(\d+)\s*s(?:ec(?:ond)?s?)?$',
    );
    final minSecMatch = minSec.firstMatch(t);
    if (minSecMatch != null) {
      final minutes = int.tryParse(minSecMatch.group(1)!);
      final seconds = int.tryParse(minSecMatch.group(2)!);
      if (minutes != null && seconds != null) {
        return minutes * 60 + seconds;
      }
    }

    final secondsOnly = RegExp(r'^(\d+)\s*s(?:ec(?:onds?)?)?$');
    final secMatch = secondsOnly.firstMatch(t);
    if (secMatch != null) {
      return int.tryParse(secMatch.group(1)!);
    }

    return null;
  }

  static int sumTrackSeconds(List<PlaylistTrack> tracks) {
    var total = 0;
    for (final track in tracks) {
      total += parseToSeconds(track.duration) ?? 0;
    }
    return total;
  }

  static int targetSeconds(int targetMinutes) => targetMinutes * 60;

  static int minAcceptableSeconds(int targetMinutes) =>
      targetSeconds(targetMinutes) - toleranceSeconds;

  static int maxAcceptableSeconds(int targetMinutes) =>
      targetSeconds(targetMinutes) + toleranceSeconds;

  static bool isWithinTolerance(int actualSeconds, int targetMinutes) {
    if (actualSeconds <= 0) return false;
    return actualSeconds >= minAcceptableSeconds(targetMinutes) &&
        actualSeconds <= maxAcceptableSeconds(targetMinutes);
  }

  static bool isTooShort(int actualSeconds, int targetMinutes) =>
      actualSeconds < minAcceptableSeconds(targetMinutes);

  /// Rough track count to plan duration (not a fixed requirement).
  static int planningTrackCount(int targetMinutes) {
    final target = targetSeconds(targetMinutes);
    return (target / averageTrackSeconds).ceil().clamp(4, 24);
  }

  static int suggestedAdditionalTracks(int secondsNeeded) {
    if (secondsNeeded <= 0) return 0;
    return (secondsNeeded / averageTrackSeconds).ceil().clamp(1, 12);
  }

  static int maxGenerationAttempts(int targetMinutes) {
    if (targetMinutes >= 45) return 5;
    if (targetMinutes >= 30) return 4;
    return 3;
  }

  static int maxExtensionAttempts(int targetMinutes) =>
      targetMinutes >= 40 ? 2 : 1;

  /// OpenAI completion output cap for most chat models.
  static const outputTokenLimit = 4096;

  static int maxOutputTokens(int targetMinutes) {
    if (targetMinutes >= 30) return outputTokenLimit;
    return 4000;
  }

  static String formatMinutesSeconds(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    if (s == 0) return '$m min';
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
