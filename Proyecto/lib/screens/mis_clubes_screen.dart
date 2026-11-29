import 'package:material_ui/material_ui.dart';

import '../data/datos_ejemplo.dart';
import '../models/club.dart';
import '../services/toast_service.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';
import 'club_form_screen.dart';
import 'detalle_club_screen.dart';

/// 7 · Mis clubes — TabBar · TabBarView · ListTile(onLongPress)
/// 9 · Confirmar (Delete) — showDialog · AlertDialog
/// 10 · Toast de éxito — android.widget.Toast vía MethodChannel
class MisClubesScreen extends StatelessWidget {
  const MisClubesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inscripciones = inscripcionesDemo;
    final administrados = clubesDemo.where((c) => c.administradoPorMi).toList();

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
            ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final insc in inscripciones)
                  _TarjetaMiembro(club: clubPorId(insc.clubId), desde: insc.fecha),
                const _Ayuda(texto: 'Mantén presionado un club para salir'),
              ],
            ),
            ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final club in administrados)
                  Card(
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
                const _Ayuda(texto: 'Toca un club para editarlo'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaMiembro extends StatelessWidget {
  const _TarjetaMiembro({required this.club, required this.desde});

  final Club club;
  final DateTime desde;

  Future<void> _confirmarSalida(BuildContext context) async {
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
    if (salir == true) {
      await ToastService.mostrar('Saliste de ${club.nombre}');
    }
  }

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
          MaterialPageRoute(builder: (_) => DetalleClubScreen(club: club)),
        ),
        onLongPress: () => _confirmarSalida(context),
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
