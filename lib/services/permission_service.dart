import 'package:permission_handler/permission_handler.dart';

/// طلب أذونات المايك (والحركة عند الحاجة) — بدون تخزين.
class PermissionService {
  /// يطلب إذن التسجيل الصوتي؛ يعيد true إذا كان مسموحًا أو بعد منحه.
  Future<bool> ensureMicrophone() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// للحساسات:عادة لا تحتاج إذنًا على Android؛ iOS قد يحتاج Motion عبر وصف في Info.plist فقط.
  Future<bool> ensureMotionIfNeeded() async {
    // reserved لأنّ معظم الأجهزة لا تطلب حواراً للـ accelerometer
    return true;
  }
}
