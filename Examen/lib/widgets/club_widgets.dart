import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../utils/formato.dart';

/// Logo circular del club (CircleAvatar).
class ClubAvatar extends StatelessWidget {
  const ClubAvatar({super.key, required this.club, this.radio = 24});

  final Club club;
  final double radio;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radio,
      backgroundColor: club.categoria.color,
      child: Text(club.emoji, style: TextStyle(fontSize: radio * .95)),
    );
  }
}

/// Etiqueta «Abierto» / «Cupos llenos» (Chip).
class EstadoChip extends StatelessWidget {
  const EstadoChip({super.key, required this.club, this.largo = false});

  final Club club;
  final bool largo;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final String texto;
    final Color fondo;
    final Color frente;
    final IconData icono;
    if (club.aceptaInscripciones) {
      texto = largo ? 'Inscripciones abiertas' : 'Abierto';
      fondo = const Color(0xFFCDEFD6);
      frente = const Color(0xFF0B5D2A);
      icono = Icons.check_circle;
    } else if (club.lleno) {
      texto = 'Cupos llenos';
      fondo = s.errorContainer;
      frente = s.onErrorContainer;
      icono = Icons.block;
    } else {
      texto = largo ? 'Inscripciones cerradas' : 'Cerrado';
      fondo = s.surfaceContainerHighest;
      frente = s.onSurfaceVariant;
      icono = Icons.lock_outline;
    }
    return Chip(
      avatar: Icon(icono, size: 16, color: frente),
      label: Text(texto),
      labelStyle: TextStyle(
        color: frente,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      backgroundColor: fondo,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 2),
    );
  }
}

/// Tarjeta de un club en Explorar (Card + ListTile).
class ClubCard extends StatelessWidget {
  const ClubCard({super.key, required this.club, this.onTap, this.esMiembro = false});

  final Club club;
  final VoidCallback? onTap;
  final bool esMiembro;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        titleAlignment: ListTileTitleAlignment.center,
        leading: ClubAvatar(club: club, radio: 26),
        title: Text(
          club.nombre,
          style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${club.categoria.etiqueta} · ${club.miembros} miembros'),
            const SizedBox(height: 6),
            Row(
              children: [
                EstadoChip(club: club),
                const SizedBox(width: 8),
                Icon(Icons.schedule, size: 14, color: t.colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(horarioCorto(club), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ],
        ),
        trailing: esMiembro
            ? Tooltip(
                message: 'Ya eres miembro',
                child: Icon(Icons.how_to_reg, color: t.colorScheme.primary),
              )
            : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// Miembros en fila superpuesta (Stack + CircleAvatar).
class AvatarStack extends StatelessWidget {
  const AvatarStack({super.key, required this.iniciales, this.radio = 18});

  final List<String> iniciales;
  final double radio;

  static const _colores = [
    Color(0xFFD7E3FF),
    Color(0xFFFFD9E2),
    Color(0xFFCDEFD6),
    Color(0xFFFFE6C2),
  ];

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final paso = radio * 1.35;
    return SizedBox(
      width: radio * 2 + paso * (iniciales.length - 1),
      height: radio * 2,
      child: Stack(
        children: [
          for (var i = 0; i < iniciales.length; i++)
            Positioned(
              left: i * paso,
              child: CircleAvatar(
                radius: radio,
                backgroundColor: s.surface,
                child: CircleAvatar(
                  radius: radio - 2,
                  backgroundColor: _colores[i % _colores.length],
                  child: Text(
                    iniciales[i],
                    style: TextStyle(
                      fontSize: radio * .6,
                      fontWeight: FontWeight.w700,
                      color: s.onSurface,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Cuadrícula para elegir el logo del club. Devuelve el emoji elegido.
Future<String?> elegirLogo(BuildContext context, List<String> emojis) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Elige el logo del club', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final e in emojis)
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pop(ctx, e),
                    child: Ink(
                      decoration: BoxDecoration(
                        color: Theme.of(ctx).colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(e, style: const TextStyle(fontSize: 30)),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
