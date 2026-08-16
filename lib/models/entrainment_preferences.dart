/// Entrainment session defaults and notification toggles (Settings + onboarding).
class EntrainmentPreferences {
  const EntrainmentPreferences({
    required this.sessionMinutes,
    required this.sessionReminders,
    required this.heartRateAlerts,
    required this.hapticFeedback,
  });

  final int sessionMinutes;
  final bool sessionReminders;
  final bool heartRateAlerts;
  final bool hapticFeedback;

  static const defaults = EntrainmentPreferences(
    sessionMinutes: 30,
    sessionReminders: true,
    heartRateAlerts: false,
    hapticFeedback: true,
  );

  EntrainmentPreferences copyWith({
    int? sessionMinutes,
    bool? sessionReminders,
    bool? heartRateAlerts,
    bool? hapticFeedback,
  }) {
    return EntrainmentPreferences(
      sessionMinutes: sessionMinutes ?? this.sessionMinutes,
      sessionReminders: sessionReminders ?? this.sessionReminders,
      heartRateAlerts: heartRateAlerts ?? this.heartRateAlerts,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
    );
  }
}
