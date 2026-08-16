import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import '../models/wearable_sync_status.dart';

/// Reads heart rate from Apple Health (Apple Watch) or Health Connect (Wear OS, etc.).
class WearableHealthService extends ChangeNotifier {
  WearableHealthService._();

  static final WearableHealthService instance = WearableHealthService._();

  final Health _health = Health();

  static const _heartRateTypes = [HealthDataType.HEART_RATE];
  static const _readPermissions = [HealthDataAccess.READ];

  static const _pollInterval = Duration(seconds: 8);
  static const _staleAfter = Duration(minutes: 3);
  static const _maxHistory = 24;

  bool _configured = false;
  Timer? _pollTimer;
  int _pollGeneration = 0;

  WearableSyncStatus status = WearableSyncStatus.unavailable;
  int? latestBpm;
  DateTime? lastSampleAt;
  final List<int> _bpmHistory = [];

  bool get isSupported =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  bool get hasFreshSample {
    if (latestBpm == null || lastSampleAt == null) return false;
    return DateTime.now().difference(lastSampleAt!) < _staleAfter;
  }

  String get platformLabel {
    if (Platform.isIOS) return 'Apple Watch';
    if (Platform.isAndroid) return 'Wear OS / Health Connect';
    return 'Smartwatch';
  }

  String get metricsSourceLabel {
    if (!isSupported) return 'Health data not available on this device';
    if (status == WearableSyncStatus.connected && hasFreshSample) {
      return 'Live trends from $platformLabel via ${Platform.isIOS ? 'Health' : 'Health Connect'}';
    }
    return 'Connect $platformLabel to see live heart rate';
  }

  String get watchChipLabel => switch (status) {
        WearableSyncStatus.connected => 'Connected',
        WearableSyncStatus.waitingForData => 'Syncing…',
        WearableSyncStatus.permissionRequired => 'Connect',
        WearableSyncStatus.permissionDenied => 'Denied',
        WearableSyncStatus.unavailable => 'N/A',
      };

  List<double> get chartSamples {
    if (_bpmHistory.length >= 4) {
      return _bpmHistory.map((e) => e.toDouble()).toList();
    }
    if (latestBpm != null) {
      return List<double>.filled(12, latestBpm!.toDouble());
    }
    return const [68, 70, 72, 74, 73, 71, 69, 72, 75, 73, 70, 68];
  }

  String? get liveSubtitle {
    if (!isSupported) return 'Health sync not supported on this device';
    if (status == WearableSyncStatus.permissionRequired) {
      return 'Tap Connect to read heart rate from your watch';
    }
    if (status == WearableSyncStatus.permissionDenied) {
      return 'Allow heart rate access in Health settings';
    }
    if (hasFreshSample && lastSampleAt != null) {
      final ago = DateTime.now().difference(lastSampleAt!);
      if (ago.inSeconds < 60) return 'Live · $platformLabel · just now';
      return 'Live · $platformLabel · ${ago.inMinutes}m ago';
    }
    return 'Waiting for $platformLabel heart rate…';
  }

  Future<void> initialize() async {
    if (!isSupported) {
      status = WearableSyncStatus.unavailable;
      notifyListeners();
      return;
    }

    try {
      await _health.configure();
      _configured = true;

      final available = _health.isDataTypeAvailable(HealthDataType.HEART_RATE);
      if (!available) {
        status = WearableSyncStatus.unavailable;
        notifyListeners();
        return;
      }

      await _refreshStatus();
      startMonitoring();
    } catch (_) {
      status = WearableSyncStatus.unavailable;
      notifyListeners();
    }
  }

  void startMonitoring() {
    if (!_configured) return;
    _pollTimer?.cancel();
    final generation = ++_pollGeneration;
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      _pollHeartRate(generation: generation);
    });
    _pollHeartRate(generation: generation);
  }

  void stopMonitoring() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<bool> requestPermissions() async {
    if (!_configured || !isSupported) return false;

    try {
      final granted = await _health.requestAuthorization(
        _heartRateTypes,
        permissions: _readPermissions,
      );
      await _refreshStatus();
      if (granted && status == WearableSyncStatus.permissionRequired) {
        status = WearableSyncStatus.waitingForData;
        notifyListeners();
      }
      await _pollHeartRate();
      return granted;
    } catch (_) {
      status = WearableSyncStatus.permissionDenied;
      notifyListeners();
      return false;
    }
  }

  Future<void> _refreshStatus() async {
    if (!_configured) return;

    try {
      final has = await _health.hasPermissions(
        _heartRateTypes,
        permissions: _readPermissions,
      );
      if (has == true) {
        status = hasFreshSample
            ? WearableSyncStatus.connected
            : WearableSyncStatus.waitingForData;
      } else {
        status = WearableSyncStatus.permissionRequired;
      }
    } catch (_) {
      status = WearableSyncStatus.permissionRequired;
    }
    notifyListeners();
  }

  Future<void> _pollHeartRate({int? generation}) async {
    if (!_configured) return;
    if (generation != null && generation != _pollGeneration) return;

    final now = DateTime.now();
    try {
      final points = await _health.getHealthDataFromTypes(
        types: _heartRateTypes,
        startTime: now.subtract(const Duration(hours: 2)),
        endTime: now,
      );

      HealthDataPoint? newest;
      for (final point in points) {
        if (point.type != HealthDataType.HEART_RATE) continue;
        if (newest == null || point.dateTo.isAfter(newest.dateTo)) {
          newest = point;
        }
      }

      if (newest != null) {
        final bpm = _bpmFromPoint(newest);
        if (bpm != null && bpm >= 35 && bpm <= 220) {
          latestBpm = bpm;
          lastSampleAt = newest.dateTo;
          _pushHistory(bpm);
          status = WearableSyncStatus.connected;
          notifyListeners();
          return;
        }
      }

      await _refreshStatus();
      if (status != WearableSyncStatus.permissionRequired &&
          status != WearableSyncStatus.permissionDenied) {
        status = WearableSyncStatus.waitingForData;
        notifyListeners();
      }
    } catch (_) {
      await _refreshStatus();
    }
  }

  int? _bpmFromPoint(HealthDataPoint point) {
    final value = point.value;
    if (value is NumericHealthValue) {
      return value.numericValue.round();
    }
    return null;
  }

  void _pushHistory(int bpm) {
    if (_bpmHistory.isNotEmpty && _bpmHistory.last == bpm) return;
    _bpmHistory.add(bpm);
    while (_bpmHistory.length > _maxHistory) {
      _bpmHistory.removeAt(0);
    }
  }

  @override
  void dispose() {
    stopMonitoring();
    super.dispose();
  }
}
