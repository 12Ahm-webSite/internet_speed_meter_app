import 'package:workmanager/workmanager.dart';
import 'speed_service.dart';
import 'notification_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      print('🔄 بدء قياس السرعة في الخلفية - ${DateTime.now()}');
      
      final speedData = await SpeedService().measureSpeed();
      
      if (speedData.download > 0 || speedData.upload > 0) {
        await NotificationService().showNotification(
          '⚡ سرعة الإنترنت',
          '⬇️ ${speedData.download.toStringAsFixed(2)} KB/s | ⬆️ ${speedData.upload.toStringAsFixed(2)} KB/s',
        );
        
        print('✅ تم إرسال الإشعار: Download=${speedData.download.toStringAsFixed(2)} KB/s');
      } else {
        print('⚠️ لا توجد قراءة صحيحة');
      }
      
      return true;
    } catch (e) {
      print('❌ خطأ في الخدمة الخلفية: $e');
      return false;
    }
  });
}

class BackgroundService {
  static bool _isInitialized = false;

  /// تشغيل الخدمة الخلفية
  static Future<void> startBackgroundMeasurement() async {
    if (_isInitialized) {
      print('ℹ️ الخدمة الخلفية تعمل بالفعل');
      return;
    }

    try {
      // تهيئة Workmanager
      await Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: true, // ضع false في الإنتاج
      );

      // تسجيل المهمة الدورية (كل 15 دقيقة على الأقل)
      await Workmanager().registerPeriodicTask(
        'speedMeasurement',
        'measureSpeed',
        frequency: const Duration(minutes: 15), // الحد الأدنى هو 15 دقيقة
        initialDelay: const Duration(seconds: 5), // التأخير الأولي
        constraints: Constraints(
          networkType: NetworkType.connected, // يتطلب اتصال إنترنت
          requiresBatteryNotLow: false,
          requiresCharging: false,
          requiresDeviceIdle: false,
          requiresStorageNotLow: false,
        ),
        backoffPolicy: BackoffPolicy.exponential, // إعادة محاولة مع تأخير متزايد
        backoffPolicyDelay: const Duration(minutes: 1),
      );

      _isInitialized = true;
      print('✅ تم تفعيل الخدمة الخلفية بنجاح');
    } catch (e) {
      print('❌ خطأ في تفعيل الخدمة الخلفية: $e');
    }
  }

  /// إيقاف الخدمة الخلفية
  static Future<void> stopBackgroundMeasurement() async {
    try {
      await Workmanager().cancelByUniqueName('speedMeasurement');
      _isInitialized = false;
      print('✅ تم إيقاف الخدمة الخلفية');
    } catch (e) {
      print('❌ خطأ في إيقاف الخدمة الخلفية: $e');
    }
  }

  /// التحقق من حالة الخدمة
  static bool isRunning() => _isInitialized;
}
