import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../services/user_preferences.dart';
import '../services/user_profile_firestore_service.dart';
import '../widgets/auth_screen_shell.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  static const routeName = '/profile';

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _profileFirestore = UserProfileFirestoreService();

  final _weightController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _restingHrController = TextEditingController();
  final _healthNotesController = TextEditingController();

  static const List<MapEntry<String, String>> _sexChoices = [
    MapEntry('unspecified', 'Prefer not to say'),
    MapEntry('female', 'Female'),
    MapEntry('male', 'Male'),
    MapEntry('other', 'Other'),
  ];

  bool _loading = true;
  bool _saving = false;
  String _sexValue = 'unspecified';
  String? _errorText;

  bool _hqHeartRhythm = false;
  bool _hqMedsLowerHr = false;
  bool _hqAthleticLowRhr = false;
  bool _hqDiabetesAutonomic = false;
  bool _hqBradycardiaSymptoms = false;
  bool _hqRecentMajorHealth = false;

  @override
  void dispose() {
    _weightController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _restingHrController.dispose();
    _healthNotesController.dispose();
    super.dispose();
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

  static double? _readFirestoreDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  static int? _readFirestoreInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.round();
    if (v is num) return v.round();
    return int.tryParse(v.toString());
  }

  static bool _readBool(dynamic v, [bool fallback = false]) {
    if (v is bool) return v;
    if (v is int) return v != 0;
    if (v is num) return v != 0;
    return fallback;
  }

  Map<String, dynamic> _healthQuestionnaireToMap() {
    return {
      'healthHistory1': _hqHeartRhythm,
      'healthHistory2': _hqMedsLowerHr,
      'healthHistory3': _hqAthleticLowRhr,
      'healthHistory4': _hqDiabetesAutonomic,
      'healthHistory5': _hqBradycardiaSymptoms,
      'healthHistory6': _hqRecentMajorHealth,
      'healthHistoryFRQ': _healthNotesController.text.trim(),
    };
  }

  void _applyHealthQuestionnaireMap(Map<String, dynamic> m) {
    UserPreferences.migrateLegacyHealthQuestionnaireKeys(m);
    _hqHeartRhythm = _readBool(m['healthHistory1']);
    _hqMedsLowerHr = _readBool(m['healthHistory2']);
    _hqAthleticLowRhr = _readBool(m['healthHistory3']);
    _hqDiabetesAutonomic = _readBool(m['healthHistory4']);
    _hqBradycardiaSymptoms = _readBool(m['healthHistory5']);
    _hqRecentMajorHealth = _readBool(m['healthHistory6']);
    final notes = m['healthHistoryFRQ'];
    _healthNotesController.text =
        notes is String ? notes : (notes?.toString() ?? '');
  }

  void _applyValuesToForm({
    required double? weightKg,
    required int? ageYrs,
    required double? heightCm,
    required int? restingHr,
    required String gender,
  }) {
    _weightController.text = weightKg == null
        ? ''
        : (weightKg == weightKg.roundToDouble()
            ? '${weightKg.round()}'
            : weightKg.toStringAsFixed(1));
    _ageController.text = ageYrs == null ? '' : '$ageYrs';
    _heightController.text = heightCm == null
        ? ''
        : (heightCm == heightCm.roundToDouble()
            ? '${heightCm.round()}'
            : heightCm.toStringAsFixed(1));
    _restingHrController.text = restingHr == null ? '' : '$restingHr';
    if (_sexChoices.any((e) => e.key == gender)) {
      _sexValue = gender;
    } else {
      _sexValue = 'unspecified';
    }
  }

  Future<void> _load() async {
    double? weightKg;
    int? ageYrs;
    double? heightCm;
    int? restingHr;
    String gender = 'unspecified';
    var loadedFromFirestore = false;
    Map<String, dynamic> hqMap =
        await UserPreferences.getHealthQuestionnaireMap();

    if (Firebase.apps.isNotEmpty) {
      try {
        final d = await _profileFirestore.load();
        if (d != null && d.isNotEmpty) {
          loadedFromFirestore = true;
          weightKg = _readFirestoreDouble(d['weightKg']);
          ageYrs = _readFirestoreInt(d['ageYrs']);
          heightCm = _readFirestoreDouble(d['heightCm']);
          restingHr = _readFirestoreInt(d['restingHeartRate']);
          final g = d['gender'];
          if (g is String && _sexChoices.any((e) => e.key == g)) {
            gender = g;
          }
          hqMap = UserProfileFirestoreService.healthQuestionnaireFromProfileDoc(d);
        }
      } catch (_) {
        loadedFromFirestore = false;
      }
    }

    if (!loadedFromFirestore) {
      weightKg = await UserPreferences.getProfileWeightKg();
      ageYrs = await UserPreferences.getProfileAgeYears();
      heightCm = await UserPreferences.getProfileHeightCm();
      restingHr = await UserPreferences.getProfileRestingHeartRate();
      gender = await UserPreferences.getProfileSex();
    }

    if (!mounted) return;
    setState(() {
      _applyValuesToForm(
        weightKg: weightKg,
        ageYrs: ageYrs,
        heightCm: heightCm,
        restingHr: restingHr,
        gender: gender,
      );
      _applyHealthQuestionnaireMap(hqMap);
      _loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  double? _parseOptionalDouble(
    String raw, {
    required double min,
    required double max,
    required String label,
  }) {
    final t = raw.trim();
    if (t.isEmpty) return null;
    final v = double.tryParse(t.replaceAll(',', '.'));
    if (v == null || v < min || v > max) {
      throw FormatException(label);
    }
    return v;
  }

  int? _parseOptionalInt(
    String raw, {
    required int min,
    required int max,
    required String label,
  }) {
    final t = raw.trim();
    if (t.isEmpty) return null;
    final v = int.tryParse(t);
    if (v == null || v < min || v > max) {
      throw FormatException(label);
    }
    return v;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorText = null);

    double? weightKg;
    int? ageYears;
    double? heightCm;
    int? restingHr;

    try {
      weightKg = _parseOptionalDouble(
        _weightController.text,
        min: 25,
        max: 350,
        label: 'weight',
      );
      ageYears = _parseOptionalInt(
        _ageController.text,
        min: 10,
        max: 115,
        label: 'age',
      );
      heightCm = _parseOptionalDouble(
        _heightController.text,
        min: 90,
        max: 230,
        label: 'height',
      );
      restingHr = _parseOptionalInt(
        _restingHrController.text,
        min: 35,
        max: 120,
        label: 'restingHeartRate',
      );
    } on FormatException catch (e) {
      String msg = 'Check your entries and try again.';
      if (e.message == 'weight') {
        msg = 'Weight must be a number between 25 and 350 kg, or empty.';
      } else if (e.message == 'age') {
        msg = 'Age must be a whole number between 10 and 115, or empty.';
      } else if (e.message == 'height') {
        msg = 'Height must be a number between 90 and 230 cm, or empty.';
      } else if (e.message == 'restingHeartRate') {
        msg =
            'Resting heart rate must be a whole number between 35 and 120 BPM, or empty.';
      }
      setState(() => _errorText = msg);
      return;
    }

    setState(() => _saving = true);

    if (Firebase.apps.isEmpty) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(
        'Firebase is not available on this build. Profile was not saved.',
        error: true,
      );
      return;
    }

    final hq = _healthQuestionnaireToMap();

    try {
      await _profileFirestore.save({
        'weightKg': weightKg ?? FieldValue.delete(),
        'ageYrs': ageYears ?? FieldValue.delete(),
        'heightCm': heightCm ?? FieldValue.delete(),
        'restingHeartRate': restingHr ?? FieldValue.delete(),
        'gender': _sexValue,
        'healthHistory1': hq['healthHistory1'],
        'healthHistory2': hq['healthHistory2'],
        'healthHistory3': hq['healthHistory3'],
        'healthHistory4': hq['healthHistory4'],
        'healthHistory5': hq['healthHistory5'],
        'healthHistory6': hq['healthHistory6'],
        'healthHistoryFRQ': hq['healthHistoryFRQ'],
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        _snack('Could not save profile to Firebase.', error: true);
      }
      return;
    }

    await Future.wait([
      UserPreferences.setProfileWeightKg(weightKg),
      UserPreferences.setProfileAgeYears(ageYears),
      UserPreferences.setProfileHeightCm(heightCm),
      UserPreferences.setProfileSex(_sexValue),
      UserPreferences.setProfileRestingHeartRate(restingHr),
      UserPreferences.setHealthQuestionnaireMap(
        Map<String, dynamic>.from(hq),
      ),
    ]);

    if (!mounted) return;
    setState(() => _saving = false);
    _snack('Profile saved.');
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthScreenShell(
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        style: IconButton.styleFrom(
                          foregroundColor:
                              Colors.white.withValues(alpha: 0.85),
                        ),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 22,
                        ),
                      ),
                    ),
                    Text(
                      'Profile',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Body metrics and resting heart rate help tailor entrainment cues and target zones.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.72),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 20),
                    AuthGlassPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _FieldLabel(textTheme: textTheme, text: 'Weight (kg)'),
                          const SizedBox(height: 8),
                          _ProfileTextField(
                            controller: _weightController,
                            hintText: 'e.g. 72',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            enabled: !_saving,
                          ),
                          const SizedBox(height: 18),
                          _FieldLabel(textTheme: textTheme, text: 'Age (years)'),
                          const SizedBox(height: 8),
                          _ProfileTextField(
                            controller: _ageController,
                            hintText: 'e.g. 42',
                            keyboardType: TextInputType.number,
                            enabled: !_saving,
                          ),
                          const SizedBox(height: 18),
                          _FieldLabel(textTheme: textTheme, text: 'Height (cm)'),
                          const SizedBox(height: 8),
                          _ProfileTextField(
                            controller: _heightController,
                            hintText: 'Optional',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            enabled: !_saving,
                          ),
                          const SizedBox(height: 18),
                          _FieldLabel(
                            textTheme: textTheme,
                            text: 'Gender (for physiology modeling)',
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _sexChoices.map((e) {
                              final sel = _sexValue == e.key;
                              return ChoiceChip(
                                label: Text(e.value),
                                selected: sel,
                                onSelected: _saving
                                    ? null
                                    : (_) => setState(() => _sexValue = e.key),
                                labelStyle: TextStyle(
                                  color: sel
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.78),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                                selectedColor: const Color(0xFF5EB5C5)
                                    .withValues(alpha: 0.45),
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.06),
                                side: BorderSide(
                                  color: sel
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
                          const SizedBox(height: 18),
                          _FieldLabel(
                            textTheme: textTheme,
                            text: 'Resting heart rate (BPM)',
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Typical HR at rest; helps calibrate tempo and zones.',
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.48),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _ProfileTextField(
                            controller: _restingHrController,
                            hintText: 'Optional',
                            keyboardType: TextInputType.number,
                            enabled: !_saving,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'HEALTH HISTORY',
                      style: textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.42),
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Optional. Helps interpret resting HR and tune entrainment — not a medical diagnosis.',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.55),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AuthGlassPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _HealthToggleRow(
                            textTheme: textTheme,
                            title:
                                'Heart rhythm or structural heart disease',
                            subtitle:
                                'e.g. arrhythmia, heart failure — can change how HR responds.',
                            value: _hqHeartRhythm,
                            onChanged: _saving
                                ? null
                                : (v) =>
                                    setState(() => _hqHeartRhythm = v),
                          ),
                          Divider(
                            height: 22,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          _HealthToggleRow(
                            textTheme: textTheme,
                            title: 'Medications that often lower heart rate',
                            subtitle:
                                'e.g. beta blockers — resting HR may read lower than expected.',
                            value: _hqMedsLowerHr,
                            onChanged: _saving
                                ? null
                                : (v) =>
                                    setState(() => _hqMedsLowerHr = v),
                          ),
                          Divider(
                            height: 22,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          _HealthToggleRow(
                            textTheme: textTheme,
                            title: 'Athletic or naturally low resting HR',
                            subtitle:
                                'Trained or baseline bradycardia without symptoms — context for low numbers.',
                            value: _hqAthleticLowRhr,
                            onChanged: _saving
                                ? null
                                : (v) =>
                                    setState(() => _hqAthleticLowRhr = v),
                          ),
                          Divider(
                            height: 22,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          _HealthToggleRow(
                            textTheme: textTheme,
                            title: 'Diabetes-related autonomic issues',
                            subtitle:
                                'If diagnosed — HR variability and targets can differ.',
                            value: _hqDiabetesAutonomic,
                            onChanged: _saving
                                ? null
                                : (v) =>
                                    setState(() => _hqDiabetesAutonomic = v),
                          ),
                          Divider(
                            height: 22,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          _HealthToggleRow(
                            textTheme: textTheme,
                            title: 'Dizziness, fainting, or chest pain with slow HR',
                            subtitle:
                                'Safety context when interpreting low resting HR.',
                            value: _hqBradycardiaSymptoms,
                            onChanged: _saving
                                ? null
                                : (v) =>
                                    setState(() => _hqBradycardiaSymptoms = v),
                          ),
                          Divider(
                            height: 22,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          _HealthToggleRow(
                            textTheme: textTheme,
                            title: 'Major illness or hospitalization (past year)',
                            subtitle:
                                'Recovery can shift baselines including resting HR.',
                            value: _hqRecentMajorHealth,
                            onChanged: _saving
                                ? null
                                : (v) =>
                                    setState(() => _hqRecentMajorHealth = v),
                          ),
                          Divider(
                            height: 22,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          _FieldLabel(
                            textTheme: textTheme,
                            text: 'Anything else?',
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Short note for your care team or future app logic (optional).',
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.48),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _ProfileTextField(
                            controller: _healthNotesController,
                            hintText: 'Optional',
                            keyboardType: TextInputType.multiline,
                            maxLines: 3,
                            enabled: !_saving,
                          ),
                        ],
                      ),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _errorText!,
                        style: textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFFFFC2C2),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF5D748C)
                              .withValues(alpha: 0.70),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Save profile'),
                      ),
                    ),
                  ],
                ),
            ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.textTheme, required this.text});

  final TextTheme textTheme;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: textTheme.labelLarge?.copyWith(
        color: Colors.white.withValues(alpha: 0.85),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _HealthToggleRow extends StatelessWidget {
  const _HealthToggleRow({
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

InputDecoration _profileInputDecoration() {
  return InputDecoration(
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.06),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: const Color(0xFF5EB5C5).withValues(alpha: 0.65),
        width: 1.5,
      ),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}

class _ProfileTextField extends StatelessWidget {
  const _ProfileTextField({
    required this.controller,
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
    required this.enabled,
  });

  final TextEditingController controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: enabled,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      cursorColor: const Color(0xFF7FD4DE),
      decoration: _profileInputDecoration().copyWith(
        hintText: hintText,
        hintStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.35),
        ),
        errorStyle: TextStyle(
          color: const Color(0xFFFFC2C2).withValues(alpha: 0.95),
          fontWeight: FontWeight.w600,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: const Color(0xFFFFC2C2).withValues(alpha: 0.65),
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: const Color(0xFFFFC2C2).withValues(alpha: 0.75),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
