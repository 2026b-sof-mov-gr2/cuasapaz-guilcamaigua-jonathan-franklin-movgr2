import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const EpnClubesApp());
}

/// EPN Clubes — clubes y grupos estudiantiles de la EPN en una sola app.
/// Versión Examen: CRUD funcional en memoria.
class EpnClubesApp extends StatefulWidget {
  const EpnClubesApp({super.key});

  @override
  State<EpnClubesApp> createState() => _EpnClubesAppState();
}

class _EpnClubesAppState extends State<EpnClubesApp> {
  final _estado = AppState();

  @override
  void dispose() {
    _estado.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      estado: _estado,
      child: MaterialApp(
        title: 'EPN Clubes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.claro,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const LoginScreen(),
      ),
    );
  }
}
