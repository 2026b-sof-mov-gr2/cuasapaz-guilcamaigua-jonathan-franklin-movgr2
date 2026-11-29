import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';
import 'inscripcion_sheet.dart';

/// 3 · Detalle del club — Chip · LinearProgressIndicator · Stack · FilledButton
class DetalleClubScreen extends StatelessWidget {
  const DetalleClubScreen({super.key, required this.club});

  final Club club;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final progreso = club.cupos == 0 ? 0.0 : (club.miembros / club.cupos).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(tooltip: 'Compartir', onPressed: () {}, icon: const Icon(Icons.share_outlined)),
          IconButton(tooltip: 'Favorito', onPressed: () {}, icon: const Icon(Icons.favorite_border)),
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
            club.categoria.etiqueta,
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
          Row(
            children: [
              const AvatarStack(iniciales: ['DP', 'AP', 'MR']),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  club.miembros > 3 ? 'y ${club.miembros - 3} miembros más' : 'Miembros del club',
                  style: t.textTheme.bodyMedium?.copyWith(color: s.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Contactar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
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
