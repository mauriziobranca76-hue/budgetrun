package it.branca.budgetrun

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pending: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pending = kindOf(intent)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "budgetrun/quick").also { ch ->
            ch.setMethodCallHandler { call, result ->
                when (call.method) {
                    // Richiesta arrivata all'avvio a freddo: la consegna una volta sola.
                    "pending" -> { result.success(pending); pending = null }
                    // Fine dell'inserimento rapido: torna a ciò che c'era prima.
                    "back" -> { moveTaskToBack(true); result.success(null) }
                    else -> result.notImplemented()
                }
            }
        }
    }

    // App già aperta: il widget invia una nuova richiesta.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        kindOf(intent)?.let { channel?.invokeMethod("add", it) }
    }

    private fun kindOf(i: Intent?): String? =
        if (i?.action == QuickAddWidget.ACTION_ADD) i.getStringExtra(QuickAddWidget.EXTRA_KIND) ?: "expense" else null
}
