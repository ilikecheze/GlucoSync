import 'package:flutter/material.dart';

import '../services/user_preferences.dart';
import '../widgets/auth_screen_shell.dart';

class MusicSurveyPage extends StatefulWidget {
  const MusicSurveyPage({super.key});

  static const routeName = '/music-survey';

  @override
  State<MusicSurveyPage> createState() => _MusicSurveyPageState();
}

class _MusicSurveyPageState extends State<MusicSurveyPage> {
  static const _allGenres = <String>[
    'Pop',
    'Hip Hop',
    'EDM',
    'Rock',
    'Lo-Fi',
    'Jazz',
    'Classical',
    'R&B',
    'Country',
    'Indie',
    'Metal',
    'Reggaeton',
  ];

  bool _loading = true;
  bool _saving = false;
  String? _errorText;

  final Set<String> _selectedGenres = {};
  String _tempo = 'medium'; // slow | medium | fast
  RangeValues _bpm = const RangeValues(80, 140);
  bool _explicitOk = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final genres = await UserPreferences.getMusicGenres();
    final tempo = await UserPreferences.getMusicTempoPreference();
    final bpmMin = await UserPreferences.getMusicBpmMin();
    final bpmMax = await UserPreferences.getMusicBpmMax();
    final explicitOk = await UserPreferences.getMusicExplicitOk();

    if (!mounted) return;
    setState(() {
      _selectedGenres
        ..clear()
        ..addAll(genres);
      _tempo = (tempo == 'slow' || tempo == 'fast') ? tempo : 'medium';
      _bpm = RangeValues(bpmMin.toDouble(), bpmMax.toDouble());
      _explicitOk = explicitOk;
      _loading = false;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorText = null);

    if (_selectedGenres.isEmpty) {
      setState(() => _errorText = 'Pick at least 1 genre to continue.');
      return;
    }

    setState(() => _saving = true);
    try {
      await Future.wait([
        UserPreferences.setMusicGenres(_selectedGenres.toList()..sort()),
        UserPreferences.setMusicTempoPreference(_tempo),
        UserPreferences.setMusicBpmRange(
          min: _bpm.start.round(),
          max: _bpm.end.round(),
        ),
        UserPreferences.setMusicExplicitOk(_explicitOk),
      ]);
      if (!mounted) return;
      Navigator.of(context).maybePop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorText = 'Could not save. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthScreenShell(
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      style: IconButton.styleFrom(
                        foregroundColor: Colors.white.withValues(alpha: 0.85),
                      ),
                      icon:
                          const Icon(Icons.arrow_back_ios_new_rounded, size: 22),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: GlucoSyncLogoMark(
                      size:
                          (MediaQuery.sizeOf(context).width * 0.14).clamp(48, 72),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Music survey',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Answer a few quick questions so we can tailor sessions to your vibe.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.72),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AuthGlassPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1) What genre of music do you like?',
                          style: textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _allGenres.map((g) {
                            final selected = _selectedGenres.contains(g);
                            return FilterChip(
                              label: Text(g),
                              selected: selected,
                              onSelected: (v) {
                                setState(() {
                                  if (v) {
                                    _selectedGenres.add(g);
                                  } else {
                                    _selectedGenres.remove(g);
                                  }
                                });
                              },
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.78),
                                fontWeight: FontWeight.w700,
                              ),
                              selectedColor:
                                  const Color(0xFF5EB5C5).withValues(alpha: 0.45),
                              backgroundColor: Colors.white.withValues(alpha: 0.06),
                              side: BorderSide(
                                color: selected
                                    ? const Color(0xFF5EB5C5)
                                        .withValues(alpha: 0.6)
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
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                        Text(
                          '2) Do you like fast / medium / slow music?',
                          style: textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const [
                            ('slow', 'Slow'),
                            ('medium', 'Medium'),
                            ('fast', 'Fast'),
                          ].map((t) {
                            final value = t.$1;
                            final label = t.$2;
                            final selected = _tempo == value;
                            return ChoiceChip(
                              label: Text(label),
                              selected: selected,
                              onSelected: (_) => setState(() => _tempo = value),
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.78),
                                fontWeight: FontWeight.w700,
                              ),
                              selectedColor:
                                  const Color(0xFF5EB5C5).withValues(alpha: 0.45),
                              backgroundColor: Colors.white.withValues(alpha: 0.06),
                              side: BorderSide(
                                color: selected
                                    ? const Color(0xFF5EB5C5)
                                        .withValues(alpha: 0.6)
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
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                        Text(
                          '3) What BPM range feels best?',
                          style: textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_bpm.start.round()}–${_bpm.end.round()} BPM',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.65),
                            height: 1.35,
                          ),
                        ),
                        RangeSlider(
                          values: _bpm,
                          min: 50,
                          max: 200,
                          divisions: 150,
                          labels: RangeLabels(
                            _bpm.start.round().toString(),
                            _bpm.end.round().toString(),
                          ),
                          onChanged: (v) {
                            setState(() => _bpm = v);
                          },
                        ),
                        Divider(
                          height: 28,
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                        _SwitchRow(
                          title: '4) Explicit lyrics are OK',
                          subtitle: 'We can filter explicit tracks if you prefer.',
                          value: _explicitOk,
                          onChanged: (v) => setState(() => _explicitOk = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF5D748C).withValues(alpha: 0.70),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save'),
                    ),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorText!,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFFFC2C2),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.55),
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

