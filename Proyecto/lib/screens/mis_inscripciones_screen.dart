import 'package:material_ui/material_ui.dart';

import '../data/datos_ejemplo.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';

/// Lista de inscripciones del estudiante (se abre desde Perfil).
class MisInscripcionesScreen extends StatelessWidget {
  const MisInscripcionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Mis inscripciones')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (final insc in inscripcionesDemo)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                leading: ClubAvatar(club: clubPorId(insc.clubId), radio: 24),
                title: Text(
                  clubPorId(insc.clubId).nombre,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${insc.carrera} · ${insc.semestre} semestre\n«${insc.motivo}»',
                ),
                isThreeLine: true,
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Icon(
                      insc.recibirAvisos ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                      size: 20,
                    ),
                    const SizedBox(height: 4),
                    Text(fechaCorta(insc.fecha), style: t.textTheme.labelSmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
