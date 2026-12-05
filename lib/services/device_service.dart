import 'package:flutter/services.dart';

/// Platform Channel (MethodChannel) ke kode native Android (Kotlin).
/// Nama channel harus sama dengan di MainActivity.kt.
class DeviceService {
  static const MethodChannel _channel = MethodChannel(
    'id.ta5j.inventariskasir/device',
  );

  /// Level baterai 0-100, atau null jika tidak tersedia.
  Future<int?> getBatteryLevel() async {
    try {
      return await _channel.invokeMethod<int>('getBatteryLevel');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Getar perangkat selama [duration] milidetik.
  Future<void> vibrate({int duration = 100}) async {
    try {
      await _channel.invokeMethod<bool>('vibrate', {'duration': duration});
    } on PlatformException {
      // diabaikan: perangkat tidak punya getar
    } on MissingPluginException {
      // diabaikan: platform tidak mendukung
    }
  }

  /// Info perangkat: manufacturer, model, androidVersion, sdkInt.
  Future<Map<String, String>?> getDeviceInfo() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'getDeviceInfo',
      );
      return result?.map((k, v) => MapEntry(k, v.toString()));
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
