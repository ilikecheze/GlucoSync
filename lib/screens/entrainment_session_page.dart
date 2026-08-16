import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/wearable_health_service.dart';

class EntrainmentSessionPage extends StatefulWidget {
  const EntrainmentSessionPage({
    super.key,
    required this.sessionMinutes,
    required this.targetBpm,
    this.heartRateAlerts = false,
    this.trackTitle = 'Entrainment session',
    this.trackArtist = 'GlucoSync',
  });

  static const routeName = '/entrainment-session';

  final int sessionMinutes;
  final int targetBpm;
  final bool heartRateAlerts;
  final String trackTitle;
  final String trackArtist;

  @override
  State<EntrainmentSessionPage> createState() => _EntrainmentSessionPageState();
}

class _EntrainmentSessionPageState extends State<EntrainmentSessionPage> {
  final _wearable = WearableHealthService.instance;

  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  bool _paused = false;
  bool _alertShownThisSession = false;

  @override
  void initState() {
    super.initState();
    _wearable.addListener(_onWearableUpdate);
    _startTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _wearable.removeListener(_onWearableUpdate);
    super.dispose();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_paused) {
        setState(() => _elapsed += const Duration(seconds: 1));
      }
      _checkHeartRateAlert();
    });
  }

  void _onWearableUpdate() {
    if (!mounted) return;
    setState(() {});
    _checkHeartRateAlert();
  }

  void _checkHeartRateAlert() {
    if (!widget.heartRateAlerts || _alertShownThisSession) return;
    final bpm = _wearable.latestBpm;
    if (bpm == null || !_wearable.hasFreshSample) return;

    final diff = (bpm - widget.targetBpm).abs();
    if (diff >= 12) {
      _alertShownThisSession = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF5C4A1F),
          content: Text(
            'Heart rate $bpm BPM is ${diff > 0 ? '$diff above' : '${diff.abs()} below'} your ${widget.targetBpm} BPM target.',
          ),
        ),
      );
    }
  }

  Duration get _total => Duration(minutes: widget.sessionMinutes);

  Duration get _remaining {
    final left = _total - _elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  double get _progress =>
      (_elapsed.inMilliseconds / _total.inMilliseconds).clamp(0.0, 1.0);

  int get _liveBpm => _wearable.latestBpm ?? widget.targetBpm;

  double get _ringProgress {
    if (widget.targetBpm <= 0) return 0.5;
    return (_liveBpm / widget.targetBpm).clamp(0.2, 1.0);
  }

  int get _bpmDiff => _liveBpm - widget.targetBpm;

  String get _diffLabel {
    final d = _bpmDiff;
    if (d > 0) return '+$d';
    if (d < 0) return '$d';
    return '0';
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final syncLabel = _wearable.hasFreshSample
        ? 'Live · ${_wearable.platformLabel}'
        : 'Waiting for ${_wearable.platformLabel}…';

    return Scaffold(
      backgroundColor: const Color(0xFF0D2741),
      body: Stack(
        children: [
          const Positioned.fill(child: DecoratedBox(decoration: _gradient)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.10),
                          foregroundColor: Colors.white.withValues(alpha: 0.9),
                        ),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              'ENTRAINMENT SESSION',
                              style: textTheme.labelLarge?.copyWith(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.watch_outlined,
                                  size: 14,
                                  color: Colors.white.withValues(alpha: 0.55),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  syncLabel,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.55),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _paused = !_paused),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.10),
                          foregroundColor: Colors.white.withValues(alpha: 0.9),
                        ),
                        icon: Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded, size: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Text(
                        '${_formatDuration(_remaining)} remaining',
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: _progress,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 240,
                  child: Center(
                    child: _BpmRing(
                      bpm: _liveBpm,
                      progress: _ringProgress,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _PillButton(
                    label: _paused ? 'Paused' : 'Entrainment in progress',
                    onPressed: () => setState(() => _paused = !_paused),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _GlassPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.music_note_rounded,
                              size: 18,
                              color: Colors.white.withValues(alpha: 0.55),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'NOW PLAYING',
                              style: textTheme.labelMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.45),
                                letterSpacing: 1.0,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: Colors.white.withValues(alpha: 0.12),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                              ),
                              child: Icon(
                                Icons.music_note_rounded,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.trackTitle,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    widget.trackArtist,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.55),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _GlassPanel(
                          child: _MetricBlock(
                            label: 'TARGET',
                            value: '${widget.targetBpm}',
                            unit: 'BPM',
                            valueColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _GlassPanel(
                          child: _MetricBlock(
                            label: 'DIFFERENCE',
                            value: _diffLabel,
                            unit: 'BPM',
                            valueColor: _bpmDiff.abs() >= 12
                                ? const Color(0xFFFFC8B6)
                                : const Color(0xFF7FD4DE),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Text(
                    '${widget.sessionMinutes} min session · target ${widget.targetBpm} BPM',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.35),
                      fontWeight: FontWeight.w600,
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

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({
    required this.label,
    required this.value,
    required this.unit,
    required this.valueColor,
  });

  final String label;
  final String value;
  final String unit;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.40),
            letterSpacing: 1.0,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: textTheme.headlineMedium?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w900,
                height: 1,
                letterSpacing: -0.8,
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(
                unit,
                style: textTheme.titleSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: Colors.white.withValues(alpha: 0.12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: child,
      ),
    );
  }
}

class _BpmRing extends StatelessWidget {
  const _BpmRing({
    required this.bpm,
    required this.progress,
  });

  final int bpm;
  final double progress;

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
          CustomPaint(
            size: const Size.square(size),
            painter: _RingPainter(progress: progress),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite_rounded,
                size: 24,
                color: Colors.white.withValues(alpha: 0.92),
              ),
              const SizedBox(height: 6),
              Text(
                '$bpm',
                style: textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  letterSpacing: -1.0,
                ),
              ),
              Text(
                'BPM',
                style: textTheme.labelLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * 0.42;
    final stroke = size.shortestSide * 0.055;

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.18);

    final fgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [
          const Color(0xFFFFFFFF).withValues(alpha: 0.85),
          const Color(0xFFFFFFFF).withValues(alpha: 0.35),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, bgPaint);

    final start = -math.pi / 2;
    final sweep = (progress.clamp(0.0, 1.0)) * 2 * math.pi;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweep, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => oldDelegate.progress != progress;
}

const _gradient = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF5B3FC4),
      Color(0xFF8B3AA5),
      Color(0xFFB0428B),
    ],
    stops: [0.0, 0.55, 1.0],
  ),
);
