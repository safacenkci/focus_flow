package com.example.focus_flow

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import com.example.focus_flow.R

class FocusFlowWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        // Widget'ları güncelle
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        
        // HomeWidget plugin'den gelen güncellemeleri işle
        if (intent.action == AppWidgetManager.ACTION_APPWIDGET_UPDATE) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val appWidgetIds = appWidgetManager.getAppWidgetIds(
                android.content.ComponentName(context, FocusFlowWidgetProvider::class.java)
            )
            onUpdate(context, appWidgetManager, appWidgetIds)
        }
    }

    private fun updateAppWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        // HomeWidget plugin'in kullandığı SharedPreferences key'i
        // home_widget plugin'i "flutter.home_widget" key'ini kullanır
        val prefs = context.getSharedPreferences(
            "flutter.home_widget",
            Context.MODE_PRIVATE
        )
        
        val timeString = prefs.getString("timer_time", "00:00") ?: "00:00"
        val timerType = prefs.getString("timer_type", "Hazır") ?: "Hazır"
        val isRunning = prefs.getBoolean("timer_running", false)
        
        // Widget layout'unu oluştur
        val views = RemoteViews(context.packageName, R.layout.focus_flow_widget)
        
        // Widget içeriğini güncelle
        views.setTextViewText(R.id.timer_time, timeString)
        views.setTextViewText(R.id.timer_type, timerType)
        
        // Buton metnini güncelle
        val buttonText = if (isRunning) "Duraklat" else "Başlat"
        views.setTextViewText(R.id.timer_action, buttonText)
        
        // Buton tıklama intent'i (uygulamayı aç)
        val intent = Intent(context, com.example.focus_flow.MainActivity::class.java)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.timer_action, pendingIntent)
        
        // Widget'ı güncelle
        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}
