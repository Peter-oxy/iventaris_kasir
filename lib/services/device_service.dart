import 'package:flutter/services.dart';

/// Platform Channel (MethodChannel) ke kode native Android (Kotlin).
/// Nama channel harus sama dengan di MainActivity.kt.
class DeviceService {
  static const MethodChannel _channel =
      MethodChannel('id.ta5j.inventariskasir/device');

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

  /// Status motor getar sebagai teks, membedakan penyebab sebenarnya.
  Future<String> vibratorStatus() async {
    try {
      final has = await _channel.invokeMethod<bool>('hasVibrator');
      return (has ?? false) ? 'ada' : 'tidak ada';
    } on MissingPluginException {
      return 'belum terbaca (APK lama, build ulang)';
    } on PlatformException catch (e) {
      return 'error: ${e.code}';
    }
  }

  /// Getar selama [duration] milidetik. true jika perintah terkirim.
  Future<bool> vibrate({int duration = 200}) async {
    try {
      return await _channel
              .invokeMethod<bool>('vibrate', {'duration': duration}) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Info perangkat: manufacturer, model, androidVersion, sdkInt.
  Future<Map<String, String>?> getDeviceInfo() async {
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getDeviceInfo');
      return result?.map((k, v) => MapEntry(k, v.toString()));
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}