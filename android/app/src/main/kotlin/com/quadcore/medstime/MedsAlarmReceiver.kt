package com.quadcore.medstime

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.PowerManager
import androidx.core.app.NotificationCompat

class MedsAlarmReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_MED_ALARM = "com.quadcore.medstime.ACTION_MED_ALARM"
        const val CHANNEL_ALARMS = "medstime_alarms_channel"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION_MED_ALARM) return

        val reminderId = intent.getStringExtra("REMINDER_ID") ?: return
        val medName = intent.getStringExtra("MEDICINE_NAME") ?: "Medicine"
        val dosage = intent.getStringExtra("DOSAGE") ?: ""
        val note = intent.getStringExtra("NOTE") ?: ""
        val soundEnabled = intent.getBooleanExtra("SOUND_ENABLED", true)
        val vibrateEnabled = intent.getBooleanExtra("VIBRATE_ENABLED", true)

        // Briefly wake screen
        try {
            val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
            @Suppress("DEPRECATION")
            val wl = pm.newWakeLock(
                PowerManager.SCREEN_BRIGHT_WAKE_LOCK or PowerManager.ACQUIRE_CAUSES_WAKEUP,
                "medstime:alarm_wake"
            )
            wl.acquire(5000L)
        } catch (_: Exception) {
        }

        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ch = NotificationChannel(
                CHANNEL_ALARMS,
                "Medicine Alarms",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Time-critical medicine & booster reminders"
                enableVibration(vibrateEnabled)
                if (soundEnabled) {
                    val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                        ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                    setSound(
                        uri,
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ALARM)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build()
                    )
                } else {
                    setSound(null, null)
                }
            }
            nm.createNotificationChannel(ch)
        }

        val launchIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("TRIGGERED_REMINDER_ID", reminderId)
        }
        val pi = PendingIntent.getActivity(
            context,
            reminderId.hashCode(),
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val subtitle = buildString {
            if (dosage.isNotBlank()) append(dosage)
            if (note.isNotBlank()) {
                if (isNotEmpty()) append(" • ")
                append(note)
            }
            if (isEmpty()) append("Time to take your dose!")
        }

        val builder = NotificationCompat.Builder(context, CHANNEL_ALARMS)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("MedsTime! • $medName")
            .setContentText(subtitle)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setAutoCancel(true)
            .setContentIntent(pi)
            .setFullScreenIntent(pi, true)

        if (!soundEnabled) {
            builder.setSilent(true)
        }

        nm.notify(reminderId.hashCode(), builder.build())
    }
}
