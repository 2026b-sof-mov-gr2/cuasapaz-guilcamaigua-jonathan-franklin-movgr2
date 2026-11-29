import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const EpnClubesApp());
}

/// EPN Clubes — clubes y grupos estudiantiles de la EPN en una sola app.
class EpnClubesApp extends StatelessWidget {
  const EpnClubesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EPN Clubes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const LoginScreen(),
    );
  }
}
