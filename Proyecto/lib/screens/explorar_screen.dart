import 'package:material_ui/material_ui.dart';

import '../data/datos_ejemplo.dart';
import '../models/club.dart';
import '../widgets/club_widgets.dart';
import 'club_form_screen.dart';
import 'detalle_club_screen.dart';

/// 2 · Explorar — SearchBar · FilterChip · ListView.builder · Card · FAB
class ExplorarScreen extends StatefulWidget {
  const ExplorarScreen({super.key});

  @override
  State<ExplorarScreen> createState() => _ExplorarScreenState();
}

class _ExplorarScreenState extends State<ExplorarScreen> {
  Categoria? _filtro;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    const clubes = clubesDemo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('EPN Clubes', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Avisos',
            onPressed: () {},
            icon: const Badge(smallSize: 8, child: Icon(Icons.notifications_outlined)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchBar(
              hintText: 'Buscar club',
              leading: const Icon(Icons.search),
              trailing: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: s.primary,
                  child: Text(
                    usuarioDemo.iniciales,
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
                    onSelected: (_) => setState(() => _filtro = c),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 4, bottom: 96),
              itemCount: clubes.length,
              itemBuilder: (context, i) {
                final club = clubes[i];
                return ClubCard(
                  club: club,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => DetalleClubScreen(club: club)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ClubFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Crear club'),
      ),
    );
  }
}
