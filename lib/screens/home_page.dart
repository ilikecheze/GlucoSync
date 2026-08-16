import 'dart:io';

import 'package:flutter/material.dart';
import 'package:glucosync/screens/playlist_generator_page.dart';
import 'package:glucosync/screens/entrainment_session_page.dart';
import 'package:glucosync/screens/profile_page.dart';
import 'package:glucosync/models/entrainment_preferences.dart';
import 'package:glucosync/models/music_preference.dart';
import 'package:glucosync/services/entrainment_preferences_service.dart';
import 'package:glucosync/services/music_preference_service.dart';
import 'package:glucosync/services/user_preferences.dart';
import 'package:glucosync/services/wearable_health_service.dart';

/// Matches [WelcomePage] scaffold + gradient so the app feels cohesive.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const routeName = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _navIndex = 0;
  final PageController _pageController = PageController();
  final _wearable = WearableHealthService.instance;

  static const _scaffoldBg = Color(0xFF0D2741);

  static const _gradient = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0x995EB5C5),
        Color(0xFF355C7C),
        Color(0xFF2B3F5E),
      ],
      stops: [0.0, 0.62, 1.0],
    ),
  );

  @override
  void initState() {
    super.initState();
    _wearable.addListener(_onWearableUpdate);
    _wearable.initialize();
  }

  @override
  void dispose() {
    _wearable.removeListener(_onWearableUpdate);
    _pageController.dispose();
    super.dispose();
  }

  void _onWearableUpdate() {
    if (mounted) setState(() {});
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            error ? const Color(0xFF5C2E2E) : const Color(0xFF1A4A52),
        content: Text(msg),
      ),
    );
  }

  Future<void> _openMetricsPage() async {
    setState(() => _navIndex = 1);
    await _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openDashboardPage() async {
    setState(() => _navIndex = 0);
    await _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openLibraryPage() async {
    setState(() => _navIndex = 2);
    await _pageController.animateToPage(
      2,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openSettingsPage() async {
    setState(() => _navIndex = 3);
    await _pageController.animateToPage(
      3,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openPlaylistGenerator() async {
    await Navigator.of(context).pushNamed(PlaylistGeneratorPage.routeName);
  }

  void _onBottomNavTap(int i) {
    if (i == 1) {
      _openMetricsPage();
      return;
    }
    if (i == 2) {
      _openLibraryPage();
      return;
    }
    if (i == 3) {
      _openSettingsPage();
      return;
    }
    if (i == 0) {
      _openDashboardPage();
      return;
    }
  }

  void _onMainPageChanged(int page) {
    setState(() {
      if (page == 0) {
        if (_navIndex == 1 || _navIndex == 2 || _navIndex == 3) {
          _navIndex = 0;
        }
      } else if (page == 1) {
        _navIndex = 1;
      } else if (page == 2) {
        _navIndex = 2;
      } else {
        _navIndex = 3;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: _scaffoldBg,
      body: Stack(
        children: [
          const Positioned.fill(child: DecoratedBox(decoration: _gradient)),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: _onMainPageChanged,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HeaderRow(
                              textTheme: textTheme,
                              watchChipLabel: _wearable.watchChipLabel,
                              onWatchChipTap: _showAppleWatchSheet,
                            ),
                            const SizedBox(height: 20),
                            _GlassCard(
                              child: Column(
                                children: [
                                  _SectionLabel(
                                    icon: Icons.monitor_heart_outlined,
                                    label: 'CURRENT HEART RATE',
                                    textTheme: textTheme,
                                  ),
                                  const SizedBox(height: 16),
                                  _HeartRateRing(
                                    bpm: _wearable.latestBpm,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    _wearable.liveSubtitle ?? 'Heart rate',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.45),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            _GlassCard(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _SectionLabel(
                                          icon: Icons.trending_down,
                                          label: 'TARGET BPM',
                                          textTheme: textTheme,
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.baseline,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Text(
                                              '65',
                                              style: textTheme.displaySmall?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                                height: 1,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'BPM',
                                              style: textTheme.titleMedium?.copyWith(
                                                color: Colors.white.withValues(alpha: 0.45),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Parasympathetic zone',
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: Colors.white.withValues(alpha: 0.52),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _DeltaCallout(
                                    delta: '+10',
                                    caption: 'above',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              'QUICK ACTIONS',
                              style: textTheme.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.42),
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _StartEntrainmentCard(textTheme: textTheme),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _SmallActionTile(
                                    icon: Icons.monitor_heart_outlined,
                                    iconColor: const Color(0xFF5EB5C5),
                                    title: 'Health Metrics',
                                    textTheme: textTheme,
                                    onTap: _openMetricsPage,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SmallActionTile(
                                    icon: Icons.music_note_outlined,
                                    iconColor: const Color(0xFFB39DDB),
                                    title: 'My Playlists',
                                    textTheme: textTheme,
                                    onTap: _openLibraryPage,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _SmallActionTile(
                                    icon: Icons.queue_music_rounded,
                                    iconColor: const Color(0xFF10A37F),
                                    title: 'Playlist Generator',
                                    textTheme: textTheme,
                                    onTap: _openPlaylistGenerator,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SmallActionTile(
                                    icon: Icons.settings_outlined,
                                    iconColor: const Color(0xFF8CB4C9),
                                    title: 'Settings',
                                    textTheme: textTheme,
                                    onTap: _openSettingsPage,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _HealthMetricsPanel(
                        textTheme: textTheme,
                        onBack: _openDashboardPage,
                        bpmSamples: _wearable.chartSamples,
                        metricsSubtitle: _wearable.metricsSourceLabel,
                      ),
                      _LibraryPanel(
                        textTheme: textTheme,
                        onBack: _openDashboardPage,
                      ),
                      _SettingsPanel(
                        textTheme: textTheme,
                        onBack: _openDashboardPage,
                      ),
                    ],
                  ),
                ),
                _BottomNav(
                  currentIndex: _navIndex,
                  onChanged: _onBottomNavTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAppleWatchSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.viewPaddingOf(sheetContext).bottom,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: const Color(0xF20D2741),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white.withValues(alpha: 0.08),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Icon(
                            Icons.watch_outlined,
                            color: const Color(0xFF7FD4DE),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _wearable.platformLabel,
                                style: Theme.of(sheetContext)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Heart rate sync & troubleshooting',
                                style: Theme.of(sheetContext)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.55),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'If your watch isn’t connected or GlucoSync isn’t receiving heart rate data:',
                      style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                            height: 1.4,
                          ),
                    ),
                    const SizedBox(height: 14),
                    _WatchSheetTip(
                      icon: Icons.link,
                      text:
                          'Open the Watch app on iPhone → My Watch → confirm your watch is paired.',
                    ),
                    _WatchSheetTip(
                      icon: Icons.favorite_outline,
                      text:
                          'On Apple Watch: Settings → Privacy → Motion & Fitness — ensure Fitness Tracking is on.',
                    ),
                    _WatchSheetTip(
                      icon: Icons.health_and_safety_outlined,
                      text:
                          'iPhone Settings → Health → Data Access — allow GlucoSync to read Heart Rate.',
                    ),
                    _WatchSheetTip(
                      icon: Icons.bluetooth_connected,
                      text:
                          'Keep Bluetooth on; wear the watch snugly so readings stay reliable.',
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF5D748C).withValues(alpha: 0.85),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                      ),
                      onPressed: () async {
                        Navigator.of(sheetContext).pop();
                        final ok = await _wearable.requestPermissions();
                        if (!mounted) return;
                        _snack(
                          ok
                              ? 'Health access granted. Wear your watch for live BPM.'
                              : 'Could not connect. Check Health permissions.',
                          error: !ok,
                        );
                      },
                      child: Text('Connect ${_wearable.platformLabel}'),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: Text(
                        'Close',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WatchSheetTip extends StatelessWidget {
  const _WatchSheetTip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: const Color(0xFF5EB5C5).withValues(alpha: 0.9),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                    height: 1.35,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.textTheme,
    required this.watchChipLabel,
    required this.onWatchChipTap,
  });

  final TextTheme textTheme;
  final String watchChipLabel;
  final VoidCallback onWatchChipTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning',
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dashboard',
                style: textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onWatchChipTap,
            borderRadius: BorderRadius.circular(20),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1A4A52).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.watch_outlined,
                    size: 18,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    watchChipLabel,
                    style: textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF7FD4DE),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HealthMetricsPanel extends StatelessWidget {
  const _HealthMetricsPanel({
    required this.textTheme,
    required this.onBack,
    required this.bpmSamples,
    required this.metricsSubtitle,
  });

  final TextTheme textTheme;
  final VoidCallback onBack;
  final List<double> bpmSamples;
  final String metricsSubtitle;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                style: IconButton.styleFrom(
                  foregroundColor: Colors.white.withValues(alpha: 0.9),
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                ),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Health Metrics',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      metricsSubtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.52),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionLabel(
                  icon: Icons.show_chart,
                  label: 'HEART RATE · LAST 24H',
                  textTheme: textTheme,
                ),
                const SizedBox(height: 8),
                Text(
                  'Average 73 BPM · resting band highlighted',
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.48),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _BpmLineChartPainter(
                      samples: bpmSamples,
                      minBpm: 55,
                      maxBpm: 95,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '12a',
                      style: textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.38),
                      ),
                    ),
                    Text(
                      'Now',
                      style: textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.38),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionLabel(
                  icon: Icons.nights_stay_outlined,
                  label: 'HRV (DEMO)',
                  textTheme: textTheme,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 88,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _BpmLineChartPainter(
                      samples: const [42, 45, 44, 48, 52, 50, 47, 49, 51, 48, 46, 50],
                      minBpm: 38,
                      maxBpm: 58,
                      lineColor: const Color(0xFFB39DDB),
                      fillTopAlpha: 0.12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MockPlaylist {
  const _MockPlaylist({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.genres,
    required this.trackCount,
    required this.durationMin,
    this.bpmRange = '60–72 BPM',
  });

  final String id;
  final String title;
  final String subtitle;
  final List<String> genres;
  final int trackCount;
  final int durationMin;
  final String bpmRange;
}

const _kLibraryGenres = [
  'Ambient',
  'Classical',
  'Electronic',
  'Jazz',
  'Lo-fi',
  'Nature',
  'Piano',
  'Synth',
  'World',
];

const _kMockPlaylists = <_MockPlaylist>[
  _MockPlaylist(
    id: 'p1',
    title: 'Parasympathetic Drift',
    subtitle: 'Slow pulse for entrainment',
    genres: ['Ambient', 'Piano'],
    trackCount: 14,
    durationMin: 48,
  ),
  _MockPlaylist(
    id: 'p2',
    title: 'Forest Floor',
    subtitle: 'Organic textures + soft rhythm',
    genres: ['Nature', 'Ambient', 'World'],
    trackCount: 11,
    durationMin: 36,
  ),
  _MockPlaylist(
    id: 'p3',
    title: 'Midnight Codes',
    subtitle: 'Deep focus, minimal beats',
    genres: ['Electronic', 'Synth', 'Lo-fi'],
    trackCount: 18,
    durationMin: 52,
    bpmRange: '58–68 BPM',
  ),
  _MockPlaylist(
    id: 'p4',
    title: 'Glass & Strings',
    subtitle: 'Neo-classical calm',
    genres: ['Classical', 'Piano'],
    trackCount: 9,
    durationMin: 41,
  ),
  _MockPlaylist(
    id: 'p5',
    title: 'Blue Hour Jazz',
    subtitle: 'Warm brass, gentle swing',
    genres: ['Jazz', 'Lo-fi'],
    trackCount: 12,
    durationMin: 44,
    bpmRange: '62–75 BPM',
  ),
  _MockPlaylist(
    id: 'p6',
    title: 'Pulse Field',
    subtitle: 'Synth pads locked to tempo',
    genres: ['Synth', 'Electronic', 'Ambient'],
    trackCount: 16,
    durationMin: 55,
  ),
];

class _LibraryPanel extends StatefulWidget {
  const _LibraryPanel({
    required this.textTheme,
    required this.onBack,
  });

  final TextTheme textTheme;
  final VoidCallback onBack;

  @override
  State<_LibraryPanel> createState() => _LibraryPanelState();
}

class _LibraryPanelState extends State<_LibraryPanel> {
  final Set<String> _selectedGenres = {};

  List<_MockPlaylist> get _filteredPlaylists {
    if (_selectedGenres.isEmpty) return _kMockPlaylists.toList();
    return _kMockPlaylists
        .where((p) => p.genres.any(_selectedGenres.contains))
        .toList();
  }

  void _toggleGenre(String genre) {
    setState(() {
      if (_selectedGenres.contains(genre)) {
        _selectedGenres.remove(genre);
      } else {
        _selectedGenres.add(genre);
      }
    });
  }

  void _openPlaylistDetail(_MockPlaylist playlist) {
    Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: true,
        pageBuilder: (ctx, _, _) => _PlaylistDetailPage(playlist: playlist),
        transitionsBuilder: (ctx, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = widget.textTheme;
    final visible = _filteredPlaylists;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: widget.onBack,
                style: IconButton.styleFrom(
                  foregroundColor: Colors.white.withValues(alpha: 0.9),
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                ),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Library',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Sets tuned for GlucoSync sessions',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.52),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'GENRE PREFERENCES',
            style: textTheme.labelSmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.42),
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _selectedGenres.isEmpty
                ? 'Showing all sets. Tap genres to filter playlists below.'
                : 'Showing sets that include: ${_selectedGenres.join(', ')}',
            style: textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.55),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _kLibraryGenres.map((g) {
              final on = _selectedGenres.contains(g);
              return FilterChip(
                label: Text(g),
                selected: on,
                onSelected: (_) => _toggleGenre(g),
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: on ? Colors.white : Colors.white.withValues(alpha: 0.82),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                selectedColor: const Color(0xFF5EB5C5).withValues(alpha: 0.45),
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                side: BorderSide(
                  color: on
                      ? const Color(0xFF5EB5C5).withValues(alpha: 0.65)
                      : Colors.white.withValues(alpha: 0.14),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          Text(
            'SET PLAYLISTS',
            style: textTheme.labelSmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.42),
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            _GlassCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.music_off_outlined,
                      color: Colors.white.withValues(alpha: 0.45),
                      size: 28,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'No playlists match these genres. Clear a filter or pick another combination.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.65),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...visible.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _PlaylistSetTile(
                  playlist: p,
                  textTheme: textTheme,
                  onTap: () => _openPlaylistDetail(p),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlaylistSetTile extends StatelessWidget {
  const _PlaylistSetTile({
    required this.playlist,
    required this.textTheme,
    required this.onTap,
  });

  final _MockPlaylist playlist;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withValues(alpha: 0.07),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFFB39DDB).withValues(alpha: 0.2),
                    border: Border.all(
                      color: const Color(0xFFB39DDB).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Icon(
                    Icons.queue_music_rounded,
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlist.title,
                        style: textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        playlist.subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: playlist.genres
                            .map(
                              (g) => Text(
                                g,
                                style: textTheme.labelSmall?.copyWith(
                                  color: const Color(0xFF7FD4DE),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withValues(alpha: 0.45),
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaylistDetailPage extends StatelessWidget {
  const _PlaylistDetailPage({required this.playlist});

  final _MockPlaylist playlist;

  static const _scaffoldBg = Color(0xFF0D2741);
  static const _gradient = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0x995EB5C5),
        Color(0xFF355C7C),
        Color(0xFF2B3F5E),
      ],
      stops: [0.0, 0.62, 1.0],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tracks = List.generate(
      playlist.trackCount,
      (i) => 'Track ${i + 1} · Session layer ${(i % 3) + 1}',
    );

    return Scaffold(
      backgroundColor: _scaffoldBg,
      body: Stack(
        children: [
          const Positioned.fill(child: DecoratedBox(decoration: _gradient)),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.white.withValues(alpha: 0.9),
                        ),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                      ),
                      Expanded(
                        child: Text(
                          playlist.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlist.subtitle,
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.65),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _MetaChip(
                            icon: Icons.timer_outlined,
                            label: '${playlist.durationMin} min',
                          ),
                          _MetaChip(
                            icon: Icons.speed_outlined,
                            label: playlist.bpmRange,
                          ),
                          _MetaChip(
                            icon: Icons.music_note_outlined,
                            label: '${playlist.trackCount} tracks',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: tracks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (ctx, i) {
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {},
                          borderRadius: BorderRadius.circular(14),
                          child: Ink(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: Colors.white.withValues(alpha: 0.06),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '${i + 1}',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.38),
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      tracks[i],
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: Colors.white.withValues(alpha: 0.88),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.play_circle_outline_rounded,
                                    color: Colors.white.withValues(alpha: 0.4),
                                    size: 26,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white.withValues(alpha: 0.10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.65)),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _SettingsPanel extends StatefulWidget {
  const _SettingsPanel({
    required this.textTheme,
    required this.onBack,
  });

  final TextTheme textTheme;
  final VoidCallback onBack;

  @override
  State<_SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<_SettingsPanel> {
  final _entrainmentPrefs = EntrainmentPreferencesService();
  final _musicPreferenceService = MusicPreferenceService();

  bool _loadingPrefs = true;
  bool _sessionReminders = true;
  bool _heartRateAlerts = false;
  bool _hapticFeedback = true;
  int _defaultSessionMinutes = 30;
  MusicPreference _musicPreference = MusicPreference.normal;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final results = await Future.wait([
        _entrainmentPrefs.load(),
        _musicPreferenceService.load(),
      ]);
      if (!mounted) return;
      final prefs = results[0] as EntrainmentPreferences;
      final musicPref = results[1] as MusicPreference;
      setState(() {
        _defaultSessionMinutes = prefs.sessionMinutes;
        _sessionReminders = prefs.sessionReminders;
        _heartRateAlerts = prefs.heartRateAlerts;
        _hapticFeedback = prefs.hapticFeedback;
        _musicPreference = musicPref;
        _loadingPrefs = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingPrefs = false);
    }
  }

  Future<void> _savePreferences() async {
    final prefs = EntrainmentPreferences(
      sessionMinutes: _defaultSessionMinutes,
      sessionReminders: _sessionReminders,
      heartRateAlerts: _heartRateAlerts,
      hapticFeedback: _hapticFeedback,
    );
    try {
      await Future.wait([
        _entrainmentPrefs.save(prefs),
        _musicPreferenceService.save(_musicPreference),
      ]);
      _snack('Preferences saved');
    } catch (_) {
      _snack('Could not save preferences');
    }
  }

  Future<void> _saveMusicPreference(MusicPreference value) async {
    setState(() => _musicPreference = value);
    try {
      await _musicPreferenceService.save(value);
      _snack('Music preference saved');
    } catch (_) {
      _snack('Could not save music preference');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1A4A52),
        content: Text(msg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = widget.textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: widget.onBack,
                style: IconButton.styleFrom(
                  foregroundColor: Colors.white.withValues(alpha: 0.9),
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                ),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Settings',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Preferences & account',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.52),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _SettingsSectionLabel(textTheme: textTheme, title: 'PROFILE'),
          const SizedBox(height: 10),
          _GlassCard(
            child: Column(
              children: [
                _SettingsNavRow(
                  textTheme: textTheme,
                  icon: Icons.person_outline,
                  title: 'Profile & physiology',
                  subtitle: 'Weight, age, resting HR, and sex for modeling',
                  onTap: () {
                    Navigator.of(context).pushNamed(ProfilePage.routeName);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionLabel(textTheme: textTheme, title: 'MUSIC'),
          const SizedBox(height: 10),
          _GlassCard(
            child: _loadingPrefs
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Music preference',
                        style: textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _musicPreference.settingsSubtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.48),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: MusicPreference.values.map((pref) {
                          final sel = _musicPreference == pref;
                          return ChoiceChip(
                            label: Text(pref.label),
                            selected: sel,
                            onSelected: (_) => _saveMusicPreference(pref),
                            labelStyle: TextStyle(
                              color: sel
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.78),
                              fontWeight: FontWeight.w600,
                            ),
                            selectedColor: const Color(0xFF5EB5C5)
                                .withValues(alpha: 0.45),
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.06),
                            side: BorderSide(
                              color: sel
                                  ? const Color(0xFF5EB5C5).withValues(alpha: 0.6)
                                  : Colors.white.withValues(alpha: 0.12),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          );
                        }).toList(),
                      ),
                      Divider(
                        height: 28,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                      _SettingsNavRow(
                        textTheme: textTheme,
                        icon: Icons.queue_music_rounded,
                        title: 'Playlist Generator',
                        subtitle:
                            'Workout playlist for your saved session length',
                        onTap: () {
                          Navigator.of(context)
                              .pushNamed(PlaylistGeneratorPage.routeName);
                        },
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionLabel(textTheme: textTheme, title: 'NOTIFICATIONS'),
          const SizedBox(height: 10),
          _GlassCard(
            child: Column(
              children: [
                _SettingsSwitchRow(
                  textTheme: textTheme,
                  title: 'Session reminders',
                  subtitle: 'Nudge before a scheduled entrainment',
                  value: _sessionReminders,
                  onChanged: _loadingPrefs
                      ? null
                      : (v) {
                          setState(() => _sessionReminders = v);
                          _savePreferences();
                        },
                ),
                Divider(
                  height: 24,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                _SettingsSwitchRow(
                  textTheme: textTheme,
                  title: 'Heart rate alerts',
                  subtitle: 'When BPM leaves your target zone',
                  value: _heartRateAlerts,
                  onChanged: _loadingPrefs
                      ? null
                      : (v) {
                          setState(() => _heartRateAlerts = v);
                          _savePreferences();
                        },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionLabel(textTheme: textTheme, title: 'ENTRAINMENT'),
          const SizedBox(height: 10),
          _GlassCard(
            child: _loadingPrefs
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Default session length',
                  style: textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Used when you tap Start Entrainment',
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.48),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [20, 30, 45].map((m) {
                    final sel = _defaultSessionMinutes == m;
                    return ChoiceChip(
                      label: Text('$m min'),
                      selected: sel,
                      onSelected: (_) {
                        setState(() => _defaultSessionMinutes = m);
                        _savePreferences();
                      },
                      labelStyle: TextStyle(
                        color: sel
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.78),
                        fontWeight: FontWeight.w600,
                      ),
                      selectedColor:
                          const Color(0xFF5EB5C5).withValues(alpha: 0.45),
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      side: BorderSide(
                        color: sel
                            ? const Color(0xFF5EB5C5).withValues(alpha: 0.6)
                            : Colors.white.withValues(alpha: 0.12),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    );
                  }).toList(),
                ),
                Divider(
                  height: 28,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                _SettingsSwitchRow(
                  textTheme: textTheme,
                  title: 'Haptic feedback',
                  subtitle: 'Light taps on session start / phase changes',
                  value: _hapticFeedback,
                  onChanged: _loadingPrefs
                      ? null
                      : (v) {
                          setState(() => _hapticFeedback = v);
                          _savePreferences();
                        },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionLabel(textTheme: textTheme, title: 'DATA & ACCOUNT'),
          const SizedBox(height: 10),
          _GlassCard(
            child: Column(
              children: [
                _SettingsNavRow(
                  textTheme: textTheme,
                  icon: Icons.favorite_outline,
                  title: Platform.isIOS ? 'Apple Health' : 'Health Connect',
                  subtitle: 'Permissions & shared metrics',
                  onTap: () async {
                    final ok =
                        await WearableHealthService.instance.requestPermissions();
                    _snack(
                      ok
                          ? 'Health permissions updated.'
                          : 'Could not open health permissions.',
                    );
                  },
                ),
                Divider(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                _SettingsNavRow(
                  textTheme: textTheme,
                  icon: Icons.upload_file_outlined,
                  title: 'Export session history',
                  subtitle: 'CSV or share sheet (coming soon)',
                  onTap: () => _snack('Export is not wired up yet.'),
                ),
                Divider(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                _SettingsNavRow(
                  textTheme: textTheme,
                  icon: Icons.logout_rounded,
                  title: 'Sign out',
                  subtitle: 'End this device session',
                  iconColor: const Color(0xFFFFAB91),
                  titleColor: const Color(0xFFFFAB91),
                  onTap: () => _snack('Sign out is UI-only for now.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionLabel(textTheme: textTheme, title: 'ABOUT'),
          const SizedBox(height: 10),
          _GlassCard(
            child: Column(
              children: [
                _SettingsNavRow(
                  textTheme: textTheme,
                  icon: Icons.description_outlined,
                  title: 'Terms of use',
                  subtitle: null,
                  onTap: () => _snack('Terms placeholder.'),
                ),
                Divider(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                _SettingsNavRow(
                  textTheme: textTheme,
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy policy',
                  subtitle: null,
                  onTap: () => _snack('Privacy placeholder.'),
                ),
                Divider(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 22,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GlucoSync',
                              style: textTheme.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Version 1.0.0 (build 1)',
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionLabel extends StatelessWidget {
  const _SettingsSectionLabel({
    required this.textTheme,
    required this.title,
  });

  final TextTheme textTheme;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: textTheme.labelSmall?.copyWith(
        color: Colors.white.withValues(alpha: 0.42),
        letterSpacing: 1.2,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.textTheme,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final TextTheme textTheme;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.48),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeThumbColor: const Color(0xFF5EB5C5),
          activeTrackColor: const Color(0xFF5EB5C5).withValues(alpha: 0.45),
        ),
      ],
    );
  }
}

class _SettingsNavRow extends StatelessWidget {
  const _SettingsNavRow({
    required this.textTheme,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.titleColor,
  });

  final TextTheme textTheme;
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final ic = iconColor ?? Colors.white.withValues(alpha: 0.65);
    final tc = titleColor ?? Colors.white;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 22, color: ic),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                        color: tc,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.35),
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BpmLineChartPainter extends CustomPainter {
  _BpmLineChartPainter({
    required this.samples,
    required this.minBpm,
    required this.maxBpm,
    this.lineColor = const Color(0xFF5EB5C5),
    this.fillTopAlpha = 0.18,
  });

  final List<double> samples;
  final double minBpm;
  final double maxBpm;
  final Color lineColor;
  final double fillTopAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.length < 2) return;

    final pad = const EdgeInsets.fromLTRB(4, 8, 4, 20);
    final chartW = size.width - pad.horizontal;
    final chartH = size.height - pad.vertical;
    final origin = Offset(pad.left, pad.top);

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = origin.dy + chartH * i / 4;
      canvas.drawLine(Offset(origin.dx, y), Offset(origin.dx + chartW, y), gridPaint);
    }

    final range = (maxBpm - minBpm).clamp(1.0, double.infinity);
    Offset pointFor(int i, double v) {
      final x = origin.dx + chartW * i / (samples.length - 1);
      final t = ((v - minBpm) / range).clamp(0.0, 1.0);
      final y = origin.dy + chartH * (1 - t);
      return Offset(x, y);
    }

    final pFirst = pointFor(0, samples[0]);
    final path = Path()..moveTo(pFirst.dx, pFirst.dy);
    for (var i = 1; i < samples.length; i++) {
      final p = pointFor(i, samples[i]);
      path.lineTo(p.dx, p.dy);
    }

    final pLast = pointFor(samples.length - 1, samples[samples.length - 1]);
    final fillPath = Path.from(path)
      ..lineTo(pLast.dx, origin.dy + chartH)
      ..lineTo(pFirst.dx, origin.dy + chartH)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: fillTopAlpha),
          lineColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(origin.dx, origin.dy, chartW, chartH));
    canvas.drawPath(fillPath, fillPaint);

    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor.withValues(alpha: 0.95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final dot = pLast;
    canvas.drawCircle(
      dot,
      5,
      Paint()..color = lineColor,
    );
    canvas.drawCircle(
      dot,
      5,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _BpmLineChartPainter oldDelegate) {
    return oldDelegate.samples != samples ||
        oldDelegate.minBpm != minBpm ||
        oldDelegate.maxBpm != maxBpm;
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.icon,
    required this.label,
    required this.textTheme,
  });

  final IconData icon;
  final String label;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.45)),
        const SizedBox(width: 8),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.45),
            letterSpacing: 1.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _HeartRateRing extends StatelessWidget {
  const _HeartRateRing({required this.bpm});

  final int? bpm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const size = 200.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  const Color(0xFF1A5C66).withValues(alpha: 0.4),
                  const Color(0xFF2B7D8B).withValues(alpha: 0.55),
                  const Color(0xFF1A5C66).withValues(alpha: 0.35),
                  const Color(0xFF2B7D8B).withValues(alpha: 0.5),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2B7D8B).withValues(alpha: 0.15),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          Container(
            width: size * 0.82,
            height: size * 0.82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0D2741).withValues(alpha: 0.35),
              border: Border.all(
                color: const Color(0xFF5EB5C5).withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite,
                color: const Color(0xFF5EB5C5).withValues(alpha: 0.95),
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                bpm == null ? '--' : '$bpm',
                style: textTheme.displayMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  letterSpacing: -1,
                ),
              ),
              Text(
                'BPM',
                style: textTheme.labelLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.42),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeltaCallout extends StatelessWidget {
  const _DeltaCallout({
    required this.delta,
    required this.caption,
  });

  final String delta;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFF4A2A3D).withValues(alpha: 0.95),
        border: Border.all(color: const Color(0xFFE57373).withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            delta,
            style: textTheme.headlineSmall?.copyWith(
              color: const Color(0xFFFFAB91),
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: textTheme.labelMedium?.copyWith(
              color: const Color(0xFFFFAB91).withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartEntrainmentCard extends StatefulWidget {
  const _StartEntrainmentCard({required this.textTheme});

  final TextTheme textTheme;

  @override
  State<_StartEntrainmentCard> createState() => _StartEntrainmentCardState();
}

class _StartEntrainmentCardState extends State<_StartEntrainmentCard> {
  int _sessionMinutes = 30;
  int _targetBpm = 65;
  bool _heartRateAlerts = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await EntrainmentPreferencesService().load();
    final resting = await UserPreferences.getProfileRestingHeartRate();
    if (!mounted) return;
    setState(() {
      _sessionMinutes = prefs.sessionMinutes;
      _heartRateAlerts = prefs.heartRateAlerts;
      _targetBpm = resting ?? 65;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = widget.textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _loading
            ? null
            : () {
                Navigator.of(context).push<void>(
                  PageRouteBuilder<void>(
                    opaque: true,
                    pageBuilder: (ctx, animation, secondaryAnimation) =>
                        EntrainmentSessionPage(
                      sessionMinutes: _sessionMinutes,
                      targetBpm: _targetBpm,
                      heartRateAlerts: _heartRateAlerts,
                    ),
                    transitionsBuilder:
                        (ctx, animation, secondaryAnimation, child) {
                      final curved = CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      );
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(1, 0),
                          end: Offset.zero,
                        ).animate(curved),
                        child: child,
                      );
                    },
                  ),
                );
              },
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFF3D9A8F),
                Color(0xFF3A6FA8),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3D9A8F).withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start Entrainment',
                        style: textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _loading
                            ? 'Loading session…'
                            : '$_sessionMinutes minute session',
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white.withValues(alpha: 0.95),
                    size: 28,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallActionTile extends StatelessWidget {
  const _SmallActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.textTheme,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final TextTheme textTheme;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null ? null : () => onTap!(),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withValues(alpha: 0.07),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 20, 14, 20),
            child: Column(
              children: [
                Icon(icon, color: iconColor, size: 28),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = <_NavItem>[
      _NavItem(Icons.home_outlined, Icons.home, 'Home'),
      _NavItem(Icons.show_chart_outlined, Icons.show_chart, 'Metrics'),
      _NavItem(Icons.library_music_outlined, Icons.library_music, 'Library'),
      _NavItem(Icons.settings_outlined, Icons.settings, 'Settings'),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0D2741).withValues(alpha: 0.55),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final item = items[i];
          final selected = i == currentIndex;
          final color = selected ? const Color(0xFF5EB5C5) : Colors.white.withValues(alpha: 0.38);
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(i),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selected ? item.filled : item.outlined,
                      size: 24,
                      color: color,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: color,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.outlined, this.filled, this.label);

  final IconData outlined;
  final IconData filled;
  final String label;
}
