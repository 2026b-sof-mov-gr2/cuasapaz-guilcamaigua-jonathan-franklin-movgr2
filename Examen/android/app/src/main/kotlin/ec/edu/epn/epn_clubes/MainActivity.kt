package ec.edu.epn.epn_clubes

import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Actividad principal. Registra el MethodChannel que permite a Flutter
 * mostrar un Toast nativo de Android (android.widget.Toast).
 */
class MainActivity : FlutterActivity() {

    private val canal = "ec.edu.epn.epn_clubes/toast"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, canal)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "mostrarToast" -> {
                        val mensaje = call.argument<String>("mensaje") ?: ""
                        Toast.makeText(this, mensaje, Toast.LENGTH_SHORT).show()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
