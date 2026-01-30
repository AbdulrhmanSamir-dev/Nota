package com.example.firebase_training

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

class NotificationPublisher : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        showNotification(context)
    }

    private fun showNotification(context: Context) {
        val channelId = "daily_reminder_channel"

        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(getSmallIconRes(context)) // يستخدم ic_launcher من mipmap
            .setContentTitle("تذكير من Nota")
            .setContentText("افتح التطبيق واطّلع على ملاحظاتك") // يمكن تعديل النص أو استخدام موارد
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)

        with(NotificationManagerCompat.from(context)) {
            notify(999, builder.build())
        }
    }

    private fun getSmallIconRes(context: Context): Int {
        // تأكد اسم الأيقونة في mipmap أو drawable. هنا نستخدم ic_launcher افتراضياً.
        return context.resources.getIdentifier("app_icon", "drawable", context.packageName)
    }
}
