import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../state/app_state.dart';
import '../widgets/club_widgets.dart';
import 'club_form_screen.dart';
import 'detalle_club_screen.dart';

/// 2 · Explorar (Read) — SearchBar · FilterChip · ListView.builder · Card · FAB
class ExplorarScreen extends StatefulWidget {
  const ExplorarScreen({super.key});

  @override
  State<ExplorarScreen> createState() => _ExplorarScreenState();
}

class _ExplorarScreenState extends State<ExplorarScreen> {
  final _busqueda = TextEditingController();
  Categoria? _filtro;

  /// Navega a otra pantalla quitando el foco del buscador, para que el
  /// teclado no vuelva a abrirse al regresar.
  void _abrir(Widget pantalla) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => pantalla));
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final estado = AppScope.of(context);
    final clubes = estado.buscarClubes(texto: _busqueda.text, categoria: _filtro);

    return Scaffold(
      appBar: AppBar(
        title: const Text('EPN Clubes', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Avisos',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  estado.avisosReuniones
                      ? 'Tienes ${estado.reunionesPorSemana} reuniones esta semana'
                      : 'Los avisos de reuniones están desactivados',
                ),
              ),
            ),
            icon: Badge(
              smallSize: 8,
              isLabelVisible: estado.avisosReuniones,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchBar(
              controller: _busqueda,
              hintText: 'Buscar club',
              leading: const Icon(Icons.search),
              onChanged: (_) => setState(() {}),
              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              trailing: [
                if (_busqueda.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Limpiar',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(_busqueda.clear),
                  )
                else
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: s.primary,
                    child: Text(
                      estado.usuario.iniciales,
                      style: TextStyle(fontSize: 12, color: s.onPrimary, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor: WidgetStatePropertyAll(s.surfaceContainerHigh),
              padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('Todos'),
                  selected: _filtro == null,
                  onSelected: (_) => setState(() => _filtro = null),
                ),
                for (final c in Categoria.values) ...[
                  const SizedBox(width: 8),
                  FilterChip(
                    label: Text(c.etiqueta),
                    selected: _filtro == c,
                    onSelected: (sel) => setState(() => _filtro = sel ? c : null),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: clubes.isEmpty
                ? _SinResultados(hayBusqueda: _busqueda.text.isNotEmpty || _filtro != null)
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 96),
                    itemCount: clubes.length,
                    itemBuilder: (context, i) {
                      final club = clubes[i];
                      return ClubCard(
                        key: ValueKey(club.id),
                        club: club,
                        esMiembro: estado.esMiembro(club.id),
                        onTap: () => _abrir(DetalleClubScreen(clubId: club.id)),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(const ClubFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Crear club'),
      ),
    );
  }
}

class _SinResultados extends StatelessWidget {
  const _SinResultados({required this.hayBusqueda});

  final bool hayBusqueda;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 56, color: t.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              hayBusqueda ? 'No hay clubes que coincidan' : 'Aún no hay clubes',
              style: t.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              hayBusqueda ? 'Prueba con otra palabra o categoría' : 'Crea el primero con «Crear club»',
              style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
