package com.example.guardian_del_grimorio_digital

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.app.PendingIntent
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import android.net.Uri
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import org.json.JSONArray
import org.json.JSONObject
import com.example.guardian_del_grimorio_digital.R

class GrimorioWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_layout)
            
            // 1. Configurar Lista
            val intent = Intent(context, GrimorioWidgetService::class.java)
            intent.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            intent.data = Uri.parse(intent.toUri(Intent.URI_INTENT_SCHEME))
            views.setRemoteAdapter(R.id.widget_list, intent)
            views.setEmptyView(R.id.widget_list, R.id.empty_view)

            // 2. Configurar Click en Tareas (Check)
            val clickIntentTemplate = HomeWidgetBackgroundIntent.getBroadcast(
                context,
                Uri.parse("grimorio://check")
            )
            views.setPendingIntentTemplate(R.id.widget_list, clickIntentTemplate)

            // 3. Configurar Botón AÑADIR (+)
            val addIntent = Intent(context, MainActivity::class.java)
            addIntent.action = Intent.ACTION_VIEW
            addIntent.data = Uri.parse("grimorio://open/add_task")
            
            // --- BANDERAS CLAVE PARA QUE LA NAVEGACIÓN FUNCIONE ---
            addIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            
            val addPendingIntent = PendingIntent.getActivity(
                context, 0, addIntent, 
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.btn_add, addPendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}

class GrimorioWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return GrimorioListFactory(this.applicationContext)
    }
}

class GrimorioListFactory(val context: Context) : RemoteViewsService.RemoteViewsFactory {
    var tasks = JSONArray()

    override fun onDataSetChanged() {
        val widgetData = HomeWidgetPlugin.getData(context)
        val jsonString = widgetData.getString("tasks_list", "[]")
        tasks = JSONArray(jsonString)
    }

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.item_layout)
        try {
            val item = tasks.getJSONObject(position)
            views.setTextViewText(R.id.item_text, item.getString("title"))
            
            val fillInIntent = Intent()
            val taskId = item.getString("id")
            fillInIntent.data = Uri.parse("grimorio://check?id=$taskId")
            views.setOnClickFillInIntent(R.id.item_check, fillInIntent)
        } catch (e: Exception) {
            e.printStackTrace()
        }
        return views
    }
    override fun getCount(): Int = tasks.length()
    override fun onCreate() {}
    override fun onDestroy() {}
    override fun getLoadingView(): RemoteViews? = null
    override fun getViewTypeCount(): Int = 1
    override fun getItemId(position: Int): Long = position.toLong()
    override fun hasStableIds(): Boolean = true
}