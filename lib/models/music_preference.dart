/// Song catalog style for playlist generation (`signUpPreferences.musicPreference`).
enum MusicPreference {
  /// Well-known hits on Spotify / Apple Music (not necessarily charting today).
  normal,

  /// Songs trending now on Spotify / Apple Music charts.
  trending;

  static const firestoreNormal = 'normal';
  static const firestoreTrending = 'trending';

  static MusicPreference fromFirestore(dynamic value) {
    if (value == firestoreTrending) return MusicPreference.trending;
    return MusicPreference.normal;
  }

  String get firestoreValue => switch (this) {
        MusicPreference.normal => firestoreNormal,
        MusicPreference.trending => firestoreTrending,
      };

  String get label => switch (this) {
        MusicPreference.normal => 'Normal',
        MusicPreference.trending => 'Trending',
      };

  String get settingsSubtitle => switch (this) {
        MusicPreference.normal =>
          'Major hits widely available on Spotify & Apple Music',
        MusicPreference.trending =>
          'Songs trending right now on Spotify & Apple Music',
      };

  /// Instructions injected into AI system context.
  String get playlistSelectionRule => switch (this) {
        MusicPreference.normal =>
          'SONG PICK RULE (musicPreference=normal): Choose widely recognized, '
          'timeless major hits that are easy to find on Spotify and Apple Music '
          '(classic chart staples and evergreen popular tracks — not niche deep cuts).',
        MusicPreference.trending =>
          'SONG PICK RULE (musicPreference=trending): Choose songs that are '
          'trending **right now** on Spotify and Apple Music top charts / viral lists '
          '(current hits listeners are streaming today; avoid outdated-only catalogs).',
      };
}
