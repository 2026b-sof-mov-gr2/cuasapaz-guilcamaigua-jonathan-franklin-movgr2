import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';
import 'club_form_screen.dart';
import 'inscripcion_sheet.dart';
import 'mis_clubes_screen.dart' show confirmarSalida;

/// 3 · Detalle del club (Read) — Chip · LinearProgressIndicator · Stack · FilledButton
class DetalleClubScreen extends StatelessWidget {
  const DetalleClubScreen({super.key, required this.clubId});

  final String clubId;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final estado = AppScope.of(context);
    final club = estado.clubPorId(clubId);

    // El club pudo ser eliminado mientras esta pantalla estaba abierta.
    if (club == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Este club ya no existe')),
      );
    }

    final inscripcion = estado.inscripcionDe(club.id);
    final esMiembro = inscripcion != null;
    final progreso = club.cupos == 0 ? 0.0 : (club.miembros / club.cupos).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (club.administradoPorMi)
            IconButton(
              tooltip: 'Editar club',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ClubFormScreen(club: club)),
              ),
            ),
          IconButton(
            tooltip: 'Compartir',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Enlace de «${club.nombre}» copiado')),
            ),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Center(child: ClubAvatar(club: club, radio: 52)),
          const SizedBox(height: 16),
          Center(child: EstadoChip(club: club, largo: true)),
          const SizedBox(height: 10),
          Text(
            club.nombre,
            textAlign: TextAlign.center,
            style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            club.administradoPorMi ? '${club.categoria.etiqueta} · Lo administras tú' : club.categoria.etiqueta,
            textAlign: TextAlign.center,
            style: t.textTheme.titleSmall?.copyWith(color: s.onSurfaceVariant),
          ),
          if (club.descripcion.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(club.descripcion, style: t.textTheme.bodyLarge),
          ],
          const SizedBox(height: 12),
          _Dato(icono: Icons.schedule, titulo: horarioLargo(club), subtitulo: 'Reuniones'),
          _Dato(icono: Icons.place_outlined, titulo: club.lugar, subtitulo: 'Lugar'),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Cupos: ${club.miembros} de ${club.cupos}', style: t.textTheme.titleSmall),
              const Spacer(),
              Text('${(progreso * 100).round()} %', style: t.textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: progreso, minHeight: 10),
          ),
          const SizedBox(height: 24),
          if (club.miembros > 0)
            Row(
              children: [
                AvatarStack(
                  iniciales: [
                    if (esMiembro) estado.usuario.iniciales,
                    ...['DP', 'AP', 'MR'],
                  ].take(club.miembros.clamp(1, 3)).toList(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    club.miembros > 3 ? 'y ${club.miembros - 3} miembros más' : 'Miembros del club',
                    style: t.textTheme.bodyMedium?.copyWith(color: s.onSurfaceVariant),
                  ),
                ),
              ],
            )
          else
            Text(
              'Todavía no hay miembros. ¡Sé el primero!',
              style: t.textTheme.bodyMedium?.copyWith(color: s.onSurfaceVariant),
            ),
          if (esMiembro) ...[
            const SizedBox(height: 20),
            Card(
              margin: EdgeInsets.zero,
              color: s.secondaryContainer,
              child: ListTile(
                leading: const Icon(Icons.how_to_reg),
                title: const Text('Ya eres miembro'),
                subtitle: Text('Desde el ${fechaCorta(inscripcion.fecha)}'),
                trailing: TextButton(
                  onPressed: () => confirmarSalida(context, club),
                  child: const Text('Salir'),
                ),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Mensaje enviado al líder de «${club.nombre}»')),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Contactar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: esMiembro
                    ? FilledButton.tonalIcon(
                        onPressed: () => mostrarInscripcion(context, club, inscripcion: inscripcion),
                        icon: const Icon(Icons.edit_note),
                        label: const Text('Mi inscripción'),
                      )
                    : FilledButton.icon(
                        onPressed: club.aceptaInscripciones ? () => mostrarInscripcion(context, club) : null,
                        icon: const Icon(Icons.group_add_outlined),
                        label: const Text('Unirme'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.titulo, required this.subtitulo});

  final IconData icono;
  final String titulo;
  final String subtitulo;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: s.secondaryContainer,
        child: Icon(icono, color: s.onSecondaryContainer),
      ),
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitulo),
    );
  }
}
