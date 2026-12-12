import 'package:flutter/services.dart';

class MedsPermissionsStatus {
  final bool notifications;
  final bool exactAlarms;
  final bool overlay;
  final bool battery;

  const MedsPermissionsStatus({
    this.notifications = false,
    this.exactAlarms = false,
    this.overlay = false,
    this.battery = false,
  });

  factory MedsPermissionsStatus.fromMap(Map<dynamic, dynamic> m) {
    return MedsPermissionsStatus(
      notifications: (m['notifications'] as bool?) ?? false,
      exactAlarms: (m['exactAlarms'] as bool?) ?? false,
      overlay: (m['overlay'] as bool?) ?? false,
      battery: (m['battery'] as bool?) ?? false,
    );
  }

  bool get allGranted => notifications && exactAlarms && overlay && battery;
}

class NativeBridge {
  static const MethodChannel _channel = MethodChannel('com.quadcore.medstime/native');

  static void setAlarmIntentHandler(void Function(String reminderId) onTriggered) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onAlarmIntentTriggered') {
        final id = call.arguments as String?;
        if (id != null && id.isNotEmpty) {
          onTriggered(id);
        }
      }
    });
  }

  static Future<String?> consumePendingAlarmId() async {
    try {
      return await _channel.invokeMethod<String>('consumePendingAlarmId');
    } catch (_) {
      return null;
    }
  }

  static Future<void> syncAllAlarms(List<Map<String, dynamic>> alarms) async {
    try {
      await _channel.invokeMethod('syncAllAlarms', {'alarms': alarms});
    } catch (_) {}
  }

  static Future<void> wakeUpScreen() async {
    try {
      await _channel.invokeMethod('wakeUpScreen');
    } catch (_) {}
  }

  static Future<MedsPermissionsStatus> getPermissionsStatus() async {
    try {
      final res = await _channel.invokeMethod<Map<dynamic, dynamic>>('getPermissionsStatus');
      if (res == null) return const MedsPermissionsStatus();
      return MedsPermissionsStatus.fromMap(res);
    } catch (_) {
      return const MedsPermissionsStatus();
    }
  }

  static Future<void> requestNotificationPermission() async {
    try {
      await _channel.invokeMethod('requestNotificationPermission');
    } catch (_) {}
  }

  static Future<void> requestExactAlarmPermission() async {
    try {
      await _channel.invokeMethod('requestExactAlarmPermission');
    } catch (_) {}
  }

  static Future<bool> canDrawOverlays() async {
    try {
      final res = await _channel.invokeMethod<bool>('canDrawOverlays');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlayPermission() async {
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (_) {}
  }

  static Future<bool> isIgnoringBatteryOptimizations() async {
    try {
      final res = await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations');
      return res ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> requestIgnoreBatteryOptimizations() async {
    try {
      await _channel.invokeMethod('requestIgnoreBatteryOptimizations');
    } catch (_) {}
  }
}
