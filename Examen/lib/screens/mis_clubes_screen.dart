import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../services/toast_service.dart';
import '../state/app_state.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';
import 'club_form_screen.dart';
import 'detalle_club_screen.dart';

/// 9 · Confirmar (Delete) — showDialog · AlertDialog.
/// Si el usuario confirma, cancela la inscripción y muestra
/// 10 · Toast de éxito — android.widget.Toast vía MethodChannel.
Future<void> confirmarSalida(BuildContext context, Club club) async {
  final salir = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.logout),
      title: const Text('¿Salir del club?'),
      content: Text(
        'Dejarás de recibir avisos de «${club.nombre}». '
        'Puedes volver a inscribirte después.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salir')),
      ],
    ),
  );
  if (salir == true && context.mounted) {
    AppScope.read(context).cancelarInscripcion(club.id);
    await ToastService.mostrar('Saliste de ${club.nombre}');
  }
}

/// 7 · Mis clubes (Read) — TabBar · TabBarView · ListTile(onLongPress)
class MisClubesScreen extends StatelessWidget {
  const MisClubesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final estado = AppScope.of(context);
    final inscripciones = estado.inscripciones
        .where((i) => estado.clubPorId(i.clubId) != null)
        .toList();
    final administrados = estado.clubesAdministrados;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mis clubes'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Miembro (${inscripciones.length})'),
              Tab(text: 'Administro (${administrados.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            inscripciones.isEmpty
                ? const _Vacio(
                    icono: Icons.group_add_outlined,
                    texto: 'Aún no perteneces a ningún club',
                    detalle: 'Explora los clubes y pulsa «Unirme»',
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      for (final insc in inscripciones)
                        _TarjetaMiembro(
                          key: ValueKey(insc.id),
                          club: estado.clubPorId(insc.clubId)!,
                          desde: insc.fecha,
                        ),
                      const _Ayuda(texto: 'Mantén presionado un club para salir'),
                    ],
                  ),
            administrados.isEmpty
                ? const _Vacio(
                    icono: Icons.add_business_outlined,
                    texto: 'No administras ningún club',
                    detalle: 'Crea uno desde Explorar con «Crear club»',
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      for (final club in administrados)
                        Card(
                          key: ValueKey(club.id),
                          child: ListTile(
                            contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                            leading: ClubAvatar(club: club, radio: 24),
                            title: Text(club.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${horarioCorto(club)}\n${club.miembros} de ${club.cupos} miembros'),
                            isThreeLine: true,
                            trailing: const Icon(Icons.edit_outlined),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => ClubFormScreen(club: club)),
                            ),
                          ),
                        ),
                      const _Ayuda(texto: 'Toca un club para editarlo o eliminarlo'),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaMiembro extends StatelessWidget {
  const _TarjetaMiembro({super.key, required this.club, required this.desde});

  final Club club;
  final DateTime desde;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
        leading: ClubAvatar(club: club, radio: 24),
        title: Text(club.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${horarioCorto(club)}\nPróxima: ${proximaReunion(club)}'),
        isThreeLine: true,
        trailing: Text(
          'Miembro\ndesde ${mesCorto(desde)}',
          textAlign: TextAlign.end,
          style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DetalleClubScreen(clubId: club.id)),
        ),
        onLongPress: () => confirmarSalida(context, club),
      ),
    );
  }
}

class _Ayuda extends StatelessWidget {
  const _Ayuda({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 16, color: s.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(texto, style: TextStyle(color: s.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.icono, required this.texto, required this.detalle});

  final IconData icono;
  final String texto;
  final String detalle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 56, color: t.colorScheme.outline),
          const SizedBox(height: 12),
          Text(texto, style: t.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(detalle, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
