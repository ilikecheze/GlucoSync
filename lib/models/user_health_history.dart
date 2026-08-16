/// Health questionnaire answers from Profile (matches Firestore `healthHistory1`–`6`, `healthHistoryFRQ`).
class UserHealthHistory {
  const UserHealthHistory({
    required this.heartRhythmOrStructuralDisease,
    required this.medicationsLowerHeartRate,
    required this.athleticOrLowRestingHr,
    required this.diabetesAutonomicIssues,
    required this.symptomsWithSlowHeartRate,
    required this.recentMajorHealthChange,
    required this.freeTextNotes,
  });

  final bool heartRhythmOrStructuralDisease;
  final bool medicationsLowerHeartRate;
  final bool athleticOrLowRestingHr;
  final bool diabetesAutonomicIssues;
  final bool symptomsWithSlowHeartRate;
  final bool recentMajorHealthChange;
  final String freeTextNotes;

  factory UserHealthHistory.fromMap(Map<String, dynamic> map) {
    bool readBool(dynamic v) => v == true;

    return UserHealthHistory(
      heartRhythmOrStructuralDisease: readBool(map['healthHistory1']),
      medicationsLowerHeartRate: readBool(map['healthHistory2']),
      athleticOrLowRestingHr: readBool(map['healthHistory3']),
      diabetesAutonomicIssues: readBool(map['healthHistory4']),
      symptomsWithSlowHeartRate: readBool(map['healthHistory5']),
      recentMajorHealthChange: readBool(map['healthHistory6']),
      freeTextNotes: (map['healthHistoryFRQ'] as String?)?.trim() ?? '',
    );
  }

  bool get hasAnyFlag =>
      heartRhythmOrStructuralDisease ||
      medicationsLowerHeartRate ||
      athleticOrLowRestingHr ||
      diabetesAutonomicIssues ||
      symptomsWithSlowHeartRate ||
      recentMajorHealthChange;

  bool get isEmpty => !hasAnyFlag && freeTextNotes.isEmpty;

  /// Human-readable lines for the AI system context.
  List<String> toSummaryLines() {
    String yn(bool v) => v ? 'Yes' : 'No';

    return [
      'Heart rhythm or structural heart disease: ${yn(heartRhythmOrStructuralDisease)}',
      'Medications that often lower heart rate (e.g. beta blockers): ${yn(medicationsLowerHeartRate)}',
      'Athletic or naturally low resting HR: ${yn(athleticOrLowRestingHr)}',
      'Diabetes-related autonomic issues: ${yn(diabetesAutonomicIssues)}',
      'Dizziness, fainting, or chest pain with slow HR: ${yn(symptomsWithSlowHeartRate)}',
      'Major illness or hospitalization (past year): ${yn(recentMajorHealthChange)}',
      if (freeTextNotes.isNotEmpty) 'Additional health notes: $freeTextNotes',
    ];
  }

  /// Actionable tailoring hints the model must apply when building playlists.
  List<String> tailoringHints() {
    final hints = <String>[];

    if (heartRhythmOrStructuralDisease) {
      hints.add(
        'Avoid extreme BPM spikes; favor gradual warm-up/cool-down tracks and steady mid-tempo songs.',
      );
    }
    if (medicationsLowerHeartRate) {
      hints.add(
        'Resting HR may read lower than typical — do not push very high-intensity BPM targets; stay in their preferred BPM range.',
      );
    }
    if (athleticOrLowRestingHr) {
      hints.add(
        'User may have a trained/low baseline HR — cardio playlists can use moderately higher BPM while staying safe.',
      );
    }
    if (diabetesAutonomicIssues) {
      hints.add(
        'Favor predictable tempo progression; mention steady energy and stress reduction; avoid erratic extreme shifts.',
      );
    }
    if (symptomsWithSlowHeartRate) {
      hints.add(
        'Prioritize moderate intensity; avoid recommending all-out sprint-style playlists; suggest clinician check-in if pushing intensity.',
      );
    }
    if (recentMajorHealthChange) {
      hints.add(
        'User may be in recovery — lean toward shorter bursts, lower average BPM, and gentler cool-down tracks.',
      );
    }
    if (freeTextNotes.isNotEmpty) {
      hints.add('Factor in their additional health notes when choosing tempo and intensity.');
    }

    return hints;
  }
}
