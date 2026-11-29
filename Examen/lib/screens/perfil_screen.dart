import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import 'login_screen.dart';
import 'mis_inscripciones_screen.dart';

/// 11 · Perfil — CircleAvatar · SwitchListTile · ListTile
class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Tendrás que ingresar de nuevo con tu correo institucional.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final estado = AppScope.of(context);
    final u = estado.usuario;

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const SizedBox(height: 8),
          Center(
            child: CircleAvatar(
              radius: 46,
              backgroundColor: s.primary,
              child: Text(
                u.iniciales,
                style: t.textTheme.headlineMedium?.copyWith(color: s.onPrimary, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            u.nombre,
            textAlign: TextAlign.center,
            style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            '${u.carrera} · ${u.semestre} semestre',
            textAlign: TextAlign.center,
            style: t.textTheme.bodyMedium?.copyWith(color: s.onSurfaceVariant),
          ),
          Text(
            u.correo,
            textAlign: TextAlign.center,
            style: t.textTheme.bodySmall?.copyWith(color: s.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _Estadistica(valor: '${estado.inscripciones.length}', etiqueta: 'clubes'),
                _Estadistica(valor: '${estado.clubesAdministrados.length}', etiqueta: 'administro'),
                _Estadistica(valor: '${estado.reunionesPorSemana}', etiqueta: 'reuniones/sem'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Avisos de reuniones'),
                  value: estado.avisosReuniones,
                  onChanged: estado.cambiarAvisos,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.visibility_outlined),
                  title: const Text('Perfil visible para otros miembros'),
                  value: estado.perfilVisible,
                  onChanged: estado.cambiarPerfilVisible,
                ),
              ],
            ),
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.assignment_outlined),
                  title: const Text('Mis inscripciones'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MisInscripcionesScreen()),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.logout, color: s.error),
                  title: Text('Cerrar sesión', style: TextStyle(color: s.error)),
                  onTap: () => _cerrarSesion(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Estadistica extends StatelessWidget {
  const _Estadistica({required this.valor, required this.etiqueta});

  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        color: t.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text(
                valor,
                style: t.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: t.colorScheme.onPrimaryContainer,
                ),
              ),
              Text(etiqueta, style: TextStyle(color: t.colorScheme.onPrimaryContainer)),
            ],
          ),
        ),
      ),
    );
  }
}
