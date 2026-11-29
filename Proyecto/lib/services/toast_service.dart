import 'package:flutter/services.dart';

/// Flutter no trae Toast: se llama a `android.widget.Toast` desde Kotlin
/// mediante un [MethodChannel] (ver `MainActivity.kt`).
class ToastService {
  static const _canal = MethodChannel('ec.edu.epn.epn_clubes/toast');

  static Future<void> mostrar(String mensaje) async {
    try {
      await _canal.invokeMethod<void>('mostrarToast', {'mensaje': mensaje});
    } on PlatformException {
      // Sin Toast nativo disponible: no se muestra nada.
    } on MissingPluginException {
      // Plataforma distinta de Android (por ejemplo, pruebas).
    }
  }
}
