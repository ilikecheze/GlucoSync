import '../utils/playlist_duration.dart';
import 'playlist_track.dart';

export 'playlist_track.dart';

/// Parsed AI playlist response.
class GeneratedPlaylist {
  const GeneratedPlaylist({
    required this.tracks,
    this.totalMinutes,
    this.totalDurationSeconds,
    this.summary = '',
  });

  final List<PlaylistTrack> tracks;
  final int? totalMinutes;

  /// Optional value from model JSON; [computedDurationSeconds] sums track durations.
  final int? totalDurationSeconds;
  final String summary;

  bool get isEmpty => tracks.isEmpty;

  /// Sum of each track's `duration` field (`m:ss`).
  int get computedDurationSeconds =>
      PlaylistDuration.sumTrackSeconds(tracks);

  int get resolvedDurationSeconds =>
      totalDurationSeconds ?? computedDurationSeconds;

  bool isWithinTolerance(int targetMinutes) =>
      PlaylistDuration.isWithinTolerance(
        computedDurationSeconds,
        targetMinutes,
      );

  String formattedDurationLabel() =>
      PlaylistDuration.formatMinutesSeconds(computedDurationSeconds);

  GeneratedPlaylist mergedWith(List<PlaylistTrack> moreTracks) {
    if (moreTracks.isEmpty) return this;
    return GeneratedPlaylist(
      tracks: [...tracks, ...moreTracks],
      summary: summary,
    );
  }

  List<String> get songTitlesForDedup =>
      tracks.map((t) => t.displayTitle.toLowerCase()).toList();

  factory GeneratedPlaylist.fromJson(Map<String, dynamic> json) {
    final tracksRaw = json['tracks'] ?? json['songs'] ?? json['playlist'];
    final tracks = <PlaylistTrack>[];
    if (tracksRaw is List) {
      for (final item in tracksRaw) {
        if (item is Map<String, dynamic>) {
          final track = PlaylistTrack.fromJson(item);
          if (track.songName.isNotEmpty) tracks.add(track);
        } else if (item is Map) {
          final track = PlaylistTrack.fromJson(Map<String, dynamic>.from(item));
          if (track.songName.isNotEmpty) tracks.add(track);
        }
      }
    }

    final totalRaw = json['total_minutes'] ?? json['totalMinutes'];
    int? totalMinutes;
    if (totalRaw is int) {
      totalMinutes = totalRaw;
    } else if (totalRaw is double) {
      totalMinutes = totalRaw.round();
    } else if (totalRaw is String) {
      totalMinutes = int.tryParse(totalRaw.replaceAll(RegExp(r'[^0-9]'), ''));
    }

    final totalSecRaw =
        json['total_duration_seconds'] ?? json['totalDurationSeconds'];
    int? totalDurationSeconds;
    if (totalSecRaw is int) {
      totalDurationSeconds = totalSecRaw;
    } else if (totalSecRaw is double) {
      totalDurationSeconds = totalSecRaw.round();
    } else if (totalSecRaw is String) {
      totalDurationSeconds =
          int.tryParse(totalSecRaw.replaceAll(RegExp(r'[^0-9]'), ''));
    }

    return GeneratedPlaylist(
      tracks: tracks,
      totalMinutes: totalMinutes,
      totalDurationSeconds: totalDurationSeconds,
      summary: PlaylistTrack.readString(json['summary'] ?? json['rationale']),
    );
  }
}
