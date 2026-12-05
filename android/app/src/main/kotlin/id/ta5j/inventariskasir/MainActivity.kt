package id.ta5j.inventariskasir

import android.content.Context
import android.media.AudioAttributes
import android.os.BatteryManager
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Harus sama dengan nama channel di lib/services/device_service.dart
    private val channelName = "id.ta5j.inventariskasir/device"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getBatteryLevel" -> {
                        val level = getBatteryLevel()
                        if (level >= 0) {
                            result.success(level)
                        } else {
                            result.error("UNAVAILABLE", "Level baterai tidak tersedia", null)
                        }
                    }
                    "hasVibrator" -> {
                        result.success(getVibrator().hasVibrator())
                    }
                    "vibrate" -> {
                        val duration = (call.argument<Int>("duration") ?: 100).toLong()
                        result.success(vibrate(duration))
                    }
                    "getDeviceInfo" -> {
                        result.success(
                            mapOf(
                                "manufacturer" to Build.MANUFACTURER,
                                "model" to Build.MODEL,
                                "androidVersion" to Build.VERSION.RELEASE,
                                "sdkInt" to Build.VERSION.SDK_INT
                            )
                        )
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun getBatteryLevel(): Int {
        val manager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        return manager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }

    private fun getVibrator(): Vibrator {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            manager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }
    }

    /** true jika perintah getar berhasil dikirim, false jika terjadi error. */
    private fun vibrate(duration: Long): Boolean {
        return try {
            val vibrator = getVibrator()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val amplitude = if (vibrator.hasAmplitudeControl()) 255
                else VibrationEffect.DEFAULT_AMPLITUDE
                val effect = VibrationEffect.createOneShot(duration, amplitude)
                // Atribut alarm supaya getar tidak ditekan oleh setelan sentuhan/hemat daya
                val attributes = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
                @Suppress("DEPRECATION")
                vibrator.vibrate(effect, attributes)
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(duration)
            }
            true
        } catch (e: Exception) {
            false
        }
    }
}