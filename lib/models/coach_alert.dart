import 'package:flutter/material.dart';

/// تنبيه لحظي في الذاكرة فقط — يُزال تلقائيًا بعد انقضاء مدة العرض.
class CoachAlert {
  const CoachAlert({
    required this.id,
    required this.message,
    required this.icon,
    required this.createdAt,
  });

  final String id;
  final String message;
  final IconData icon;
  final DateTime createdAt;
}
