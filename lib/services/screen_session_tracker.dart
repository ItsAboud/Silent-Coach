import 'package:flutter/material.dart';

import '../models/coach_mode.dart';

/// تقدير «بقاء مستخدم الجهاز داخل الجلسة» + كثافة التمرير — بدون API عالمية للشاشة.
class ScreenSessionTracker {
  int foregroundSeconds = 0;
  bool appResumed = true;
  final List<DateTime> _scrollEvents = [];
  DateTime _lastScreenHint = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastScrollHint = DateTime.fromMillisecondsSinceEpoch(0);

  Duration _threshold(CoachMode m) => switch (m) {
        CoachMode.focus => const Duration(minutes: 3),
        CoachMode.health => const Duration(minutes: 3),
        CoachMode.social => const Duration(minutes: 6),
      };

  void reset() {
    foregroundSeconds = 0;
    _scrollEvents.clear();
  }

  void onResume() => appResumed = true;

  void onPause() => appResumed = false;

  void recordScroll() => _scrollEvents.add(DateTime.now());

  /// نبضة كل ثانية أثناء الجلسة النشطة.
  void tick({
    required bool sessionActive,
    required CoachMode mode,
    required void Function(String message, IconData icon, String dedupeKey)
        emit,
  }) {
    if (!sessionActive) {
      return;
    }
    if (appResumed) {
      foregroundSeconds++;
    }
    final now = DateTime.now();
    final limit = _threshold(mode).inSeconds;
    if (foregroundSeconds >= limit) {
      if (now.difference(_lastScreenHint) > const Duration(minutes: 2)) {
        emit(
          'أنت تستخدم الهاتف منذ فترة طويلة — خذ استراحة قصيرة',
          Icons.screen_lock_portrait_outlined,
          'screen',
        );
        _lastScreenHint = now;
        foregroundSeconds = 0;
      }
    }

    _scrollEvents.removeWhere(
      (t) => now.difference(t) > const Duration(seconds: 22),
    );
    if (mode == CoachMode.focus && _scrollEvents.length > 12) {
      if (now.difference(_lastScrollHint) > const Duration(seconds: 42)) {
        emit(
          'حاول التركيز على عملك — قلّل التصفح المتكرّر',
          Icons.touch_app_outlined,
          'scroll',
        );
        _lastScrollHint = now;
        _scrollEvents.clear();
      }
    }
  }
}
