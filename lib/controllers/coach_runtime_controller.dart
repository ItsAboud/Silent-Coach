import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/coach_alert.dart';
import '../models/coach_mode.dart';
import '../services/audio_analysis_engine.dart';
import '../services/coach_notification_service.dart';
import '../services/motion_analysis_engine.dart';
import '../services/permission_service.dart';
import '../services/screen_session_tracker.dart';

/// يدير الجلسة، الأوضاع، والتنبيهات في الذاكرة فقط (لا حفظ، لا خوادم).
class CoachRuntimeController extends ChangeNotifier {
  CoachRuntimeController({
    PermissionService? permissionService,
    AudioAnalysisEngine? audio,
    MotionAnalysisEngine? motion,
    ScreenSessionTracker? screen,
  })  : _permissions = permissionService ?? PermissionService(),
        _audio = audio ?? AudioAnalysisEngine(),
        _motion = motion ?? MotionAnalysisEngine(),
        _screen = screen ?? ScreenSessionTracker();

  final PermissionService _permissions;
  final AudioAnalysisEngine _audio;
  final MotionAnalysisEngine _motion;
  final ScreenSessionTracker _screen;

  final List<CoachAlert> _alerts = <CoachAlert>[];
  final Map<String, DateTime> _cooldown = <String, DateTime>{};

  CoachMode _mode = CoachMode.focus;
  bool _sessionActive = false;
  String? _sessionError;
  Timer? _tick;
  DateTime? _sessionStarted;
  bool _appInForeground = true;

  List<CoachAlert> get alerts => List.unmodifiable(_alerts);
  CoachMode get mode => _mode;
  bool get sessionActive => _sessionActive;
  String? get sessionError => _sessionError;

  void setMode(CoachMode value) {
    if (_mode == value) {
      return;
    }
    _mode = value;
    notifyListeners();
  }

  void handleAppLifecycle(AppLifecycleState state) {
    _appInForeground = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.resumed) {
      _screen.onResume();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _screen.onPause();
    }
  }

  void recordScroll() {
    if (_sessionActive) {
      _screen.recordScroll();
    }
  }

  Duration _gapFor(String key) => switch (key) {
        'loud' => const Duration(seconds: 12),
        'fast' => const Duration(seconds: 22),
        'screen' => const Duration(minutes: 2),
        'motion' => const Duration(minutes: 2),
        'scroll' => const Duration(seconds: 35),
        _ => const Duration(seconds: 18),
      };

  void _emit(String message, IconData icon, String key) {
    if (!_sessionActive) {
      return;
    }
    final now = DateTime.now();
    final last = _cooldown[key];
    if (last != null && now.difference(last) < _gapFor(key)) {
      return;
    }
    _cooldown[key] = now;

    _alerts.insert(
      0,
      CoachAlert(
        id: '${now.microsecondsSinceEpoch}_$key',
        message: message,
        icon: icon,
        createdAt: now,
      ),
    );
    if (_alerts.length > 28) {
      _alerts.removeLast();
    }

    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);

    if (!_appInForeground) {
      unawaited(CoachNotificationService.instance.showCoachAlert(message));
    }

    notifyListeners();
  }

  void _pruneAlerts() {
    final cutoff = DateTime.now().subtract(const Duration(seconds: 45));
    final before = _alerts.length;
    _alerts.removeWhere((a) => a.createdAt.isBefore(cutoff));
    if (_alerts.length != before) {
      notifyListeners();
    }
  }

  Future<void> toggleSession() async {
    if (_sessionActive) {
      await _stopAll();
      return;
    }

    _sessionError = null;
    final ok = await _permissions.ensureMicrophone();
    if (!ok) {
      _sessionError =
          'يحتاج التطبيق إذن الميكروفون للتحليل الصوتي على الجهاز فقط.';
      notifyListeners();
      return;
    }

    _sessionActive = true;
    _sessionStarted = DateTime.now();
    _screen.reset();
    notifyListeners();

    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_sessionActive) {
        return;
      }
      _screen.tick(sessionActive: _sessionActive, mode: _mode, emit: _emit);
      _pruneAlerts();
    });

    try {
      await _audio.start(_emit, onStreamError: (e) {
        _sessionError = 'حدث خطأ في بث الصوت.';
        notifyListeners();
      });
    } catch (_) {
      _sessionError = 'تعذّر بدء الميكروفون.';
      await _stopAll();
      notifyListeners();
      return;
    }

    await _motion.start(_emit, sessionStarted: _sessionStarted!);
  }

  Future<void> _stopAll() async {
    _sessionActive = false;
    _tick?.cancel();
    _tick = null;
    _sessionStarted = null;
    await _audio.stop();
    await _motion.stop();
    _screen.reset();
    notifyListeners();
  }

  Future<void> stopSession() async {
    if (_sessionActive) {
      await _stopAll();
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    unawaited(_audio.stop());
    unawaited(_motion.stop());
    super.dispose();
  }
}
