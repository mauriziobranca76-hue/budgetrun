package it.branca.budgetrun

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/** Widget della schermata Home: due tasti per aggiungere al volo una spesa o un'entrata. */
class QuickAddWidget : AppWidgetProvider() {
    companion object {
        const val ACTION_ADD = "it.branca.budgetrun.ADD"
        const val EXTRA_KIND = "kind"
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_quick_add)
            views.setOnClickPendingIntent(R.id.widget_expense, pending(context, "expense", 1))
            views.setOnClickPendingIntent(R.id.widget_income, pending(context, "income", 2))
            manager.updateAppWidget(id, views)
        }
    }

    private fun pending(context: Context, kind: String, code: Int): PendingIntent {
        val i = Intent(context, MainActivity::class.java).apply {
            action = ACTION_ADD
            putExtra(EXTRA_KIND, kind)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        return PendingIntent.getActivity(context, code, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }
}
