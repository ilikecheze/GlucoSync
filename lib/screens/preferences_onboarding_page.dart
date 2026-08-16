import 'package:flutter/material.dart';

import '../models/entrainment_preferences.dart';
import '../services/entrainment_preferences_service.dart';
import '../widgets/auth_screen_shell.dart';
import 'home_page.dart';

class PreferencesOnboardingPage extends StatefulWidget {
  const PreferencesOnboardingPage({super.key});

  static const routeName = '/preferences-onboarding';

  @override
  State<PreferencesOnboardingPage> createState() =>
      _PreferencesOnboardingPageState();
}

class _PreferencesOnboardingPageState extends State<PreferencesOnboardingPage> {
  int _defaultSessionMinutes = 30;
  bool _sessionReminders = true;
  bool _heartRateAlerts = false;
  bool _hapticFeedback = true;
  bool _loading = true;
  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await EntrainmentPreferencesService().load();
    if (!mounted) return;
    setState(() {
      _defaultSessionMinutes = prefs.sessionMinutes;
      _sessionReminders = prefs.sessionReminders;
      _heartRateAlerts = prefs.heartRateAlerts;
      _hapticFeedback = prefs.hapticFeedback;
      _loading = false;
    });
  }

  Future<void> _saveAndContinue() async {
    setState(() => _errorText = null);
    setState(() => _saving = true);
    try {
      await EntrainmentPreferencesService().save(
        EntrainmentPreferences(
          sessionMinutes: _defaultSessionMinutes,
          sessionReminders: _sessionReminders,
          heartRateAlerts: _heartRateAlerts,
          hapticFeedback: _hapticFeedback,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorText = 'Could not save preferences. Try again.';
      });
      return;
    }

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pushReplacementNamed(HomePage.routeName);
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
                      size: (MediaQuery.sizeOf(context).width * 0.14)
                          .clamp(48, 72),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your preferences',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Set the defaults you want — you can change these anytime later.',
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
                          'Default entrainment length',
                          style: textTheme.titleSmall?.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Used when you tap Start Entrainment.',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.58),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [20, 30, 45].map((m) {
                            final selected = _defaultSessionMinutes == m;
                            return ChoiceChip(
                              label: Text('$m min'),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _defaultSessionMinutes = m),
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.78),
                                fontWeight: FontWeight.w700,
                              ),
                              selectedColor: const Color(0xFF5EB5C5)
                                  .withValues(alpha: 0.45),
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.06),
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
                        _SwitchRow(
                          title: 'Session reminders',
                          subtitle: 'Nudges before scheduled sessions.',
                          value: _sessionReminders,
                          onChanged: (v) =>
                              setState(() => _sessionReminders = v),
                        ),
                        Divider(
                          height: 22,
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                        _SwitchRow(
                          title: 'Heart rate alerts',
                          subtitle: 'Notify when BPM leaves your target zone.',
                          value: _heartRateAlerts,
                          onChanged: (v) =>
                              setState(() => _heartRateAlerts = v),
                        ),
                        Divider(
                          height: 22,
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                        _SwitchRow(
                          title: 'Haptic feedback',
                          subtitle: 'Light taps on start / phase changes.',
                          value: _hapticFeedback,
                          onChanged: (v) =>
                              setState(() => _hapticFeedback = v),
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
                      onPressed: _saving ? null : _saveAndContinue,
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Continue'),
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

