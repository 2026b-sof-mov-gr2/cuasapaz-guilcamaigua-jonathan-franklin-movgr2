import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';
import 'inscripcion_sheet.dart';
import 'mis_clubes_screen.dart' show confirmarSalida;

/// Inscripciones del estudiante (se abre desde Perfil).
/// Read: lista · Update: tocar una inscripción · Delete: botón de salir.
class MisInscripcionesScreen extends StatelessWidget {
  const MisInscripcionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final estado = AppScope.of(context);
    final inscripciones = estado.inscripciones;

    return Scaffold(
      appBar: AppBar(title: Text('Mis inscripciones (${inscripciones.length})')),
      body: inscripciones.isEmpty
          ? Center(
              child: Text(
                'No tienes inscripciones',
                style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
              ),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final insc in inscripciones)
                  if (estado.clubPorId(insc.clubId) case final club?)
                    Card(
                      key: ValueKey(insc.id),
                      child: ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                        leading: ClubAvatar(club: club, radio: 24),
                        title: Text(club.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          '${insc.carrera} · ${insc.semestre} semestre · ${fechaCorta(insc.fecha)}\n'
                          '«${insc.motivo}»',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        isThreeLine: true,
                        onTap: () => mostrarInscripcion(context, club, inscripcion: insc),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              insc.recibirAvisos
                                  ? Icons.notifications_active_outlined
                                  : Icons.notifications_off_outlined,
                              size: 20,
                              color: t.colorScheme.onSurfaceVariant,
                            ),
                            IconButton(
                              tooltip: 'Salir del club',
                              icon: Icon(Icons.delete_outline, color: t.colorScheme.error),
                              onPressed: () => confirmarSalida(context, club),
                            ),
                          ],
                        ),
                      ),
                    ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Toca una inscripción para editarla',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: t.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
    );
  }
}
