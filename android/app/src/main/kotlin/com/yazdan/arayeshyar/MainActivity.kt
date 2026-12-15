package com.yazdan.arayeshyar

import android.media.AudioAttributes
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Exposes the device's own alarm / notification / ringtone sounds to Flutter
 * so appointment alarms can play a sound the user already knows.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "arayeshyar/ringtone"
    private var current: Ringtone? = null
    private val handler = Handler(Looper.getMainLooper())
    private val stopRunnable = Runnable { stop() }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "list" -> result.success(listRingtones())
                        "defaultAlarm" -> result.success(defaultAlarmUri())
                        "play" -> {
                            val uri = call.argument<String>("uri")
                            if (uri.isNullOrEmpty()) {
                                result.error("bad_uri", "empty uri", null)
                            } else {
                                play(uri, call.argument<Int>("seconds") ?: 4)
                                result.success(null)
                            }
                        }
                        "stop" -> {
                            stop()
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("ringtone_error", e.message, null)
                }
            }
    }

    private fun defaultAlarmUri(): String? {
        val alarm = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
        if (alarm != null) return alarm.toString()
        return RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)?.toString()
    }

    private fun listRingtones(): List<Map<String, Any>> {
        val out = ArrayList<Map<String, Any>>()
        val seen = HashSet<String>()

        val def = defaultAlarmUri()
        if (!def.isNullOrEmpty()) {
            seen.add(def)
            out.add(
                mapOf(
                    "title" to "آلارم پیش‌فرض گوشی",
                    "uri" to def,
                    "type" to "alarm",
                    "isDefault" to true
                )
            )
        }

        val types = intArrayOf(
            RingtoneManager.TYPE_ALARM,
            RingtoneManager.TYPE_NOTIFICATION,
            RingtoneManager.TYPE_RINGTONE
        )
        val typeNames = mapOf(
            RingtoneManager.TYPE_ALARM to "alarm",
            RingtoneManager.TYPE_NOTIFICATION to "notification",
            RingtoneManager.TYPE_RINGTONE to "ringtone"
        )

        for (type in types) {
            val rm = RingtoneManager(this)
            rm.setType(type)
            val cursor = rm.cursor ?: continue
            try {
                if (cursor.moveToFirst()) {
                    do {
                        val pos = cursor.position
                        val title = cursor.getString(RingtoneManager.TITLE_COLUMN_INDEX)
                            ?: "بدون نام"
                        val uri: Uri? = rm.getRingtoneUri(pos)
                        val key = uri?.toString() ?: continue
                        if (!seen.add(key)) continue
                        out.add(
                            mapOf(
                                "title" to title,
                                "uri" to key,
                                "type" to (typeNames[type] ?: "alarm"),
                                "isDefault" to false
                            )
                        )
                    } while (cursor.moveToNext())
                }
            } catch (_: Exception) {
                // some OEMs expose a broken media provider; skip that category
            } finally {
                try {
                    cursor.close()
                } catch (_: Exception) {
                }
            }
        }
        return out
    }

    private fun play(uri: String, seconds: Int) {
        stop()
        try {
            val r = RingtoneManager.getRingtone(applicationContext, Uri.parse(uri)) ?: return
            r.audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            r.play()
            current = r
            handler.postDelayed(stopRunnable, seconds.coerceIn(1, 15) * 1000L)
        } catch (_: Exception) {
        }
    }

    private fun stop() {
        handler.removeCallbacks(stopRunnable)
        try {
            current?.stop()
        } catch (_: Exception) {
        }
        current = null
    }

    override fun onDestroy() {
        stop()
        super.onDestroy()
    }
}
