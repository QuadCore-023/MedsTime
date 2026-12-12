package com.quadcore.medstime

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

object MedsAlarmScheduler {
    private const val PREFS = "medstime_native_alarms"
    private const val KEY_ALARMS = "scheduled_alarms_json"

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    @Synchronized
    fun syncAllAlarms(context: Context, alarms: List<Map<String, Any>>) {
        // Cancel previously stored alarms first
        cancelAllStoredAlarms(context)

        val arr = JSONArray()
        val now = System.currentTimeMillis()
        for (alarm in alarms) {
            val id = alarm["id"] as? String ?: continue
            val medName = alarm["medicineName"] as? String ?: "Medicine"
            val dosage = alarm["dosage"] as? String ?: ""
            val note = alarm["note"] as? String ?: ""
            val triggerMs = (alarm["triggerEpochMs"] as? Number)?.toLong() ?: 0L
            val sound = alarm["soundEnabled"] as? Boolean ?: true
            val vibrate = alarm["vibrateEnabled"] as? Boolean ?: true

            if (triggerMs <= now) continue

            val obj = JSONObject().apply {
                put("id", id)
                put("medicineName", medName)
                put("dosage", dosage)
                put("note", note)
                put("triggerEpochMs", triggerMs)
                put("soundEnabled", sound)
                put("vibrateEnabled", vibrate)
            }
            arr.put(obj)
            scheduleSingle(context, id, medName, dosage, note, triggerMs, sound, vibrate)
        }
        prefs(context).edit().putString(KEY_ALARMS, arr.toString()).commit()
    }

    @Synchronized
    fun rescheduleAllFromStorage(context: Context) {
        val raw = prefs(context).getString(KEY_ALARMS, "[]") ?: "[]"
        val now = System.currentTimeMillis()
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val obj = arr.getJSONObject(i)
                val triggerMs = obj.optLong("triggerEpochMs", 0L)
                if (triggerMs > now) {
                    scheduleSingle(
                        context,
                        obj.optString("id", "med_$i"),
                        obj.optString("medicineName", "Medicine"),
                        obj.optString("dosage", ""),
                        obj.optString("note", ""),
                        triggerMs,
                        obj.optBoolean("soundEnabled", true),
                        obj.optBoolean("vibrateEnabled", true)
                    )
                }
            }
        } catch (_: Exception) {
        }
    }

    private fun cancelAllStoredAlarms(context: Context) {
        val raw = prefs(context).getString(KEY_ALARMS, "[]") ?: "[]"
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val id = arr.getJSONObject(i).optString("id", "")
                if (id.isNotEmpty()) {
                    val intent = Intent(context, MedsAlarmReceiver::class.java)
                    val pi = PendingIntent.getBroadcast(
                        context,
                        id.hashCode(),
                        intent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
                    am.cancel(pi)
                }
            }
        } catch (_: Exception) {
        }
    }

    private fun scheduleSingle(
        context: Context,
        id: String,
        medicineName: String,
        dosage: String,
        note: String,
        triggerEpochMs: Long,
        soundEnabled: Boolean,
        vibrateEnabled: Boolean
    ) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, MedsAlarmReceiver::class.java).apply {
            action = MedsAlarmReceiver.ACTION_MED_ALARM
            putExtra("REMINDER_ID", id)
            putExtra("MEDICINE_NAME", medicineName)
            putExtra("DOSAGE", dosage)
            putExtra("NOTE", note)
            putExtra("SOUND_ENABLED", soundEnabled)
            putExtra("VIBRATE_ENABLED", vibrateEnabled)
        }
        val pi = PendingIntent.getBroadcast(
            context,
            id.hashCode(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                if (am.canScheduleExactAlarms()) {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerEpochMs, pi)
                } else {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerEpochMs, pi)
                }
            } else {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerEpochMs, pi)
            }
        } catch (_: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerEpochMs, pi)
        }
    }
}
