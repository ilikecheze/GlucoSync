/// A single track in an AI-generated workout playlist.
class PlaylistTrack {
  const PlaylistTrack({
    required this.songName,
    required this.artist,
    required this.duration,
    required this.bpm,
    required this.rationale,
  });

  final String songName;
  final String artist;
  final String duration;
  final int bpm;
  final String rationale;

  String get displayTitle =>
      artist.isEmpty ? songName : '$songName — $artist';

  String get durationBpmLabel => '$duration · $bpm BPM';

  factory PlaylistTrack.fromJson(Map<String, dynamic> json) {
    final bpmRaw = json['bpm'];
    final bpm = switch (bpmRaw) {
      int v => v,
      double v => v.round(),
      String v => int.tryParse(v.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
      _ => 0,
    };

    return PlaylistTrack(
      songName: readString(json['song_name'] ?? json['title'] ?? json['name']),
      artist: readString(json['artist']),
      duration: readString(json['duration']),
      bpm: bpm,
      rationale: readString(json['rationale'] ?? json['reason']),
    );
  }

  static String readString(dynamic v) {
    if (v == null) return '';
    return v.toString().trim();
  }
}
