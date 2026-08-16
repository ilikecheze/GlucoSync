import 'dart:convert';

import '../models/generated_playlist.dart';

/// Parses the model's JSON playlist payload (strips markdown fences if present).
class PlaylistResponseParser {
  const PlaylistResponseParser._();

  /// Parses `{ "tracks": [...] }` from an extension-only response.
  static List<PlaylistTrack>? tryParseAdditionalTracks(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    try {
      final decoded = jsonDecode(_extractJson(trimmed));
      if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);
        final playlist = GeneratedPlaylist.fromJson(map);
        return playlist.tracks.isEmpty ? null : playlist.tracks;
      }
      if (decoded is List) {
        final tracks = <PlaylistTrack>[];
        for (final item in decoded) {
          if (item is Map) {
            final track =
                PlaylistTrack.fromJson(Map<String, dynamic>.from(item));
            if (track.songName.isNotEmpty) tracks.add(track);
          }
        }
        return tracks.isEmpty ? null : tracks;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static GeneratedPlaylist? tryParse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final jsonText = _extractJson(trimmed);
    try {
      final decoded = jsonDecode(jsonText);
      if (decoded is! Map<String, dynamic>) {
        if (decoded is Map) {
          return GeneratedPlaylist.fromJson(Map<String, dynamic>.from(decoded));
        }
        return null;
      }
      final playlist = GeneratedPlaylist.fromJson(decoded);
      return playlist.isEmpty ? null : playlist;
    } catch (_) {
      return null;
    }
  }

  static String _extractJson(String text) {
    final fence = RegExp(
      r'```(?:json)?\s*([\s\S]*?)\s*```',
      caseSensitive: false,
    );
    final match = fence.firstMatch(text);
    if (match != null) return match.group(1)!.trim();

    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start >= 0 && end > start) {
      return text.substring(start, end + 1);
    }
    return text;
  }
}
