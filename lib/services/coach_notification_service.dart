import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// إشعارات محلية على الجهاز فقط (بدون سيرفر) — تظهر عندما يكون التطبيق في الخلفية.
class CoachNotificationService {
  CoachNotificationService._();
  static final CoachNotificationService instance = CoachNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static const String _channelId = 'silent_coach_alerts';
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    // يجب أن يكون الاسم مورداً في res/drawable (ليس mipmap فقط)
    const androidInit = AndroidInitializationSettings('ic_notification');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      ),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'Silent Coach',
        description: 'تنبيهات لحظية من المدرب — كل التحليل على جهازك',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ),
    );
    await android?.requestNotificationsPermission();

    final ios = _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);

    _initialized = true;
  }

  void _onNotificationTap(NotificationResponse response) {
    // يمكن لاحقًا فتح تبويب التنبيهات عند الضغط
  }

  /// يُستدعى عند وجود تنبيه والمستخدم خارج التطبيق.
  Future<void> showCoachAlert(String body) async {
    if (kIsWeb) {
      return;
    }
    if (!_initialized) {
      await initialize();
    }

    final id = Random().nextInt(0x3fffffff);
    const android = AndroidNotificationDetails(
      _channelId,
      'Silent Coach',
      channelDescription: 'تحليل محلي — لا يُرسل للإنترنت',
      importance: Importance.high,
      priority: Priority.high,
    );
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _plugin.show(
      id: id,
      title: 'Silent Coach',
      body: body,
      notificationDetails: const NotificationDetails(android: android, iOS: ios),
    );
  }
}
