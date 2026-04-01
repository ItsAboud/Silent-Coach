import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// مراقبة استقرار تسارع الجهاز لتقدير الجلوس/قلة الحركة (محلي فقط).
class MotionAnalysisEngine {
  StreamSubscription<UserAccelerometerEvent>? _sub;
  final List<double> _mags = [];
  DateTime? _stationarySince;
  DateTime _lastHint = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime? _sessionStarted;

  Future<void> start(
    void Function(String message, IconData icon, String dedupeKey) emit, {
    required DateTime sessionStarted,
  }) async {
    await stop();
    _sessionStarted = sessionStarted;
    _stationarySince = null;
    _mags.clear();

    _sub = userAccelerometerEventStream().listen(
      (e) {
        final m = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
        _mags.add(m);
        if (_mags.length > 100) {
          _mags.removeAt(0);
        }
        if (_mags.length < 40) {
          return;
        }
        final now = DateTime.now();
        if (_sessionStarted != null &&
            now.difference(_sessionStarted!) < const Duration(seconds: 25)) {
          return;
        }

        final mean = _mags.reduce((a, b) => a + b) / _mags.length;
        var v = 0.0;
        for (final x in _mags) {
          v += (x - mean) * (x - mean);
        }
        final std = sqrt(v / _mags.length);

        if (mean < 0.08) {
          _stationarySince = null;
          return;
        }

        if (std < 0.48) {
          _stationarySince ??= now;
          if (now.difference(_stationarySince!) > const Duration(seconds: 90) &&
              now.difference(_lastHint) > const Duration(minutes: 2)) {
            emit(
              'حان وقت الحركة — قم وتمشّى قليلًا',
              Icons.directions_walk_rounded,
              'motion',
            );
            _lastHint = now;
            _stationarySince = now;
          }
        } else {
          _stationarySince = null;
        }
      },
      onError: (_) {},
    );
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    _mags.clear();
    _stationarySince = null;
    _sessionStarted = null;
  }
}
