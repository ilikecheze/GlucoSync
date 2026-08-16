/// Phone ↔ smartwatch sync via Apple Health (iOS) or Health Connect (Android).
enum WearableSyncStatus {
  /// Desktop/web or Health APIs not available.
  unavailable,

  /// User has not granted heart-rate read access yet.
  permissionRequired,

  /// User denied access.
  permissionDenied,

  /// Authorized but no recent watch/phone HR sample.
  waitingForData,

  /// Recent heart rate sample received.
  connected,
}
