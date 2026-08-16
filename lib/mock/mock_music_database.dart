import 'dart:math';

/// Mock music "database" for local development/testing.
///
/// This is intentionally in-memory and deterministic enough to use in UI demos.
class MockMusicDatabase {
  MockMusicDatabase({int? seed}) : _rng = Random(seed);

  final Random _rng;

  List<Genre> get genres => List.unmodifiable(_genres);
  List<Artist> get artists => List.unmodifiable(_artists);
  List<Track> get tracks => List.unmodifiable(_tracks);

  Genre genreById(String id) => _genres.firstWhere((g) => g.id == id);
  Artist artistById(String id) => _artists.firstWhere((a) => a.id == id);
  Track trackById(String id) => _tracks.firstWhere((t) => t.id == id);

  List<Artist> artistsInGenre(String genreId) =>
      _artists.where((a) => a.genreIds.contains(genreId)).toList(growable: false);

  List<Track> tracksByArtist(String artistId) =>
      _tracks.where((t) => t.artistId == artistId).toList(growable: false);

  List<Track> tracksInGenre(String genreId) {
    final artistIds = artistsInGenre(genreId).map((a) => a.id).toSet();
    return _tracks.where((t) => artistIds.contains(t.artistId)).toList(growable: false);
  }

  List<Track> searchTracks(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _tracks
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            artistById(t.artistId).name.toLowerCase().contains(q) ||
            (t.album?.toLowerCase().contains(q) ?? false))
        .toList(growable: false);
  }

  /// Returns tracks closest to a target tempo.
  List<Track> tracksNearBpm(int targetBpm, {int limit = 10}) {
    final sorted = [..._tracks]
      ..sort((a, b) => (a.bpm - targetBpm).abs().compareTo((b.bpm - targetBpm).abs()));
    return sorted.take(limit.clamp(0, sorted.length)).toList(growable: false);
  }

  Track randomTrack({String? genreId}) {
    final pool = genreId == null ? _tracks : tracksInGenre(genreId);
    if (pool.isEmpty) {
      throw StateError('No tracks available for genreId=$genreId');
    }
    return pool[_rng.nextInt(pool.length)];
  }
}

class Genre {
  const Genre({
    required this.id,
    required this.name,
    this.description,
    this.typicalBpmRange,
  });

  final String id;
  final String name;
  final String? description;
  final IntRange? typicalBpmRange;
}

class Artist {
  const Artist({
    required this.id,
    required this.name,
    required this.genreIds,
    this.country,
  });

  final String id;
  final String name;
  final List<String> genreIds;
  final String? country;
}

class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artistId,
    required this.bpm,
    this.genreTags = const [],
    this.key,
    this.mode,
    this.durationMs,
    this.album,
    this.releaseYear,
    this.energy,
    this.danceability,
  });

  final String id;
  final String title;
  final String artistId;
  final int bpm;

  /// Optional extra tags (not necessarily canonical genre).
  final List<String> genreTags;

  /// Musical key like "C", "F#", "Bb".
  final String? key;

  /// Major/minor (or similar).
  final String? mode;

  final int? durationMs;
  final String? album;
  final int? releaseYear;

  /// 0..1 (loose approximation).
  final double? energy;

  /// 0..1 (loose approximation).
  final double? danceability;
}

class IntRange {
  const IntRange(this.min, this.max);

  final int min;
  final int max;

  bool contains(int value) => value >= min && value <= max;

  @override
  String toString() => '$min-$max';
}

const List<Genre> _genres = [
  Genre(
    id: 'pop',
    name: 'Pop',
    description: 'Catchy melodies, verse-chorus structure.',
    typicalBpmRange: IntRange(90, 130),
  ),
  Genre(
    id: 'hiphop',
    name: 'Hip Hop',
    description: 'Rhythmic vocal delivery over beats.',
    typicalBpmRange: IntRange(70, 110),
  ),
  Genre(
    id: 'edm',
    name: 'EDM',
    description: 'Electronic dance music built for clubs/festivals.',
    typicalBpmRange: IntRange(120, 140),
  ),
  Genre(
    id: 'rock',
    name: 'Rock',
    description: 'Guitars, drums, and strong backbeat.',
    typicalBpmRange: IntRange(90, 160),
  ),
  Genre(
    id: 'lofi',
    name: 'Lo-Fi',
    description: 'Chill, textured beats for focus/relaxation.',
    typicalBpmRange: IntRange(60, 90),
  ),
  Genre(
    id: 'jazz',
    name: 'Jazz',
    description: 'Improvisation and swing feel.',
    typicalBpmRange: IntRange(80, 200),
  ),
];

const List<Artist> _artists = [
  Artist(id: 'a1', name: 'Neon Harbor', genreIds: ['pop', 'edm'], country: 'US'),
  Artist(id: 'a2', name: 'Midnight Syntax', genreIds: ['hiphop'], country: 'CA'),
  Artist(id: 'a3', name: 'Paper Satellites', genreIds: ['rock', 'pop'], country: 'UK'),
  Artist(id: 'a4', name: 'Café Static', genreIds: ['lofi', 'jazz'], country: 'JP'),
  Artist(id: 'a5', name: 'Pulse & Prism', genreIds: ['edm'], country: 'DE'),
  Artist(id: 'a6', name: 'Blue Note Avenue', genreIds: ['jazz'], country: 'US'),
];

const List<Track> _tracks = [
  Track(
    id: 't1',
    title: 'City Lights',
    artistId: 'a1',
    bpm: 124,
    key: 'F#',
    mode: 'Minor',
    durationMs: 198000,
    album: 'Afterglow EP',
    releaseYear: 2024,
    energy: 0.78,
    danceability: 0.82,
    genreTags: ['electropop'],
  ),
  Track(
    id: 't2',
    title: 'Soft Reset',
    artistId: 'a2',
    bpm: 92,
    key: 'C',
    mode: 'Minor',
    durationMs: 174000,
    album: 'Cache Misses',
    releaseYear: 2023,
    energy: 0.63,
    danceability: 0.74,
    genreTags: ['boom-bap'],
  ),
  Track(
    id: 't3',
    title: 'Rooftop Anthem',
    artistId: 'a3',
    bpm: 148,
    key: 'E',
    mode: 'Major',
    durationMs: 213000,
    album: 'Signal & Noise',
    releaseYear: 2022,
    energy: 0.86,
    danceability: 0.61,
    genreTags: ['alt-rock'],
  ),
  Track(
    id: 't4',
    title: 'Steam From The Mug',
    artistId: 'a4',
    bpm: 74,
    key: 'Bb',
    mode: 'Major',
    durationMs: 156000,
    album: 'Quiet Hours',
    releaseYear: 2021,
    energy: 0.22,
    danceability: 0.39,
    genreTags: ['study', 'chillhop'],
  ),
  Track(
    id: 't5',
    title: 'Prismatic Drop',
    artistId: 'a5',
    bpm: 128,
    key: 'A',
    mode: 'Minor',
    durationMs: 204000,
    album: 'Spectrum Runner',
    releaseYear: 2024,
    energy: 0.91,
    danceability: 0.88,
    genreTags: ['house'],
  ),
  Track(
    id: 't6',
    title: 'Late Train Swing',
    artistId: 'a6',
    bpm: 176,
    key: 'D',
    mode: 'Major',
    durationMs: 231000,
    album: 'Platform Standards',
    releaseYear: 2020,
    energy: 0.67,
    danceability: 0.54,
    genreTags: ['bebop'],
  ),
  Track(
    id: 't7',
    title: 'Summer Receiver',
    artistId: 'a1',
    bpm: 110,
    key: 'G',
    mode: 'Major',
    durationMs: 189000,
    album: 'Afterglow EP',
    releaseYear: 2024,
    energy: 0.69,
    danceability: 0.79,
    genreTags: ['pop'],
  ),
  Track(
    id: 't8',
    title: 'Checksum Dreams',
    artistId: 'a2',
    bpm: 78,
    key: 'F',
    mode: 'Minor',
    durationMs: 162000,
    album: 'Cache Misses',
    releaseYear: 2023,
    energy: 0.48,
    danceability: 0.62,
    genreTags: ['trap', 'lo-fi'],
  ),
  Track(
    id: 't9',
    title: 'Tape Hiss Sunrise',
    artistId: 'a4',
    bpm: 82,
    key: 'Eb',
    mode: 'Major',
    durationMs: 168000,
    album: 'Quiet Hours',
    releaseYear: 2021,
    energy: 0.28,
    danceability: 0.45,
    genreTags: ['lofi'],
  ),
  Track(
    id: 't10',
    title: 'Chorus of Wires',
    artistId: 'a3',
    bpm: 132,
    key: 'B',
    mode: 'Major',
    durationMs: 207000,
    album: 'Signal & Noise',
    releaseYear: 2022,
    energy: 0.81,
    danceability: 0.58,
    genreTags: ['indie'],
  ),
];

