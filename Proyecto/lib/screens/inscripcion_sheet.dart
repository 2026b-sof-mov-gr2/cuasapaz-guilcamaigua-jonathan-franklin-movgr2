import 'package:material_ui/material_ui.dart';

import '../data/datos_ejemplo.dart';
import '../models/club.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';

/// Abre el formulario de inscripción desde abajo (showModalBottomSheet).
Future<void> mostrarInscripcion(BuildContext context, Club club) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => InscripcionSheet(club: club),
  );
}

/// 4 · Inscripción (Create) — showModalBottomSheet · DropdownMenu · SwitchListTile
class InscripcionSheet extends StatefulWidget {
  const InscripcionSheet({super.key, required this.club});

  final Club club;

  @override
  State<InscripcionSheet> createState() => _InscripcionSheetState();
}

class _InscripcionSheetState extends State<InscripcionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController(text: usuarioDemo.nombre);
  final _motivo = TextEditingController();
  String? _carrera = 'Software';
  String? _semestre = '7.º';
  bool _avisos = true;

  @override
  void dispose() {
    _nombre.dispose();
    _motivo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.paddingOf(context).bottom),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClubAvatar(club: widget.club, radio: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Unirme a ${widget.club.nombre}',
                      style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nombre,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              DropdownMenu<String>(
                expandedInsets: EdgeInsets.zero,
                requestFocusOnTap: false,
                label: const Text('Carrera'),
                leadingIcon: const Icon(Icons.school_outlined),
                initialSelection: _carrera,
                onSelected: (v) => setState(() => _carrera = v),
                dropdownMenuEntries: [
                  for (final c in carreras) DropdownMenuEntry(value: c, label: c),
                ],
              ),
              const SizedBox(height: 16),
              DropdownMenu<String>(
                expandedInsets: EdgeInsets.zero,
                requestFocusOnTap: false,
                label: const Text('Semestre'),
                leadingIcon: const Icon(Icons.timeline),
                initialSelection: _semestre,
                onSelected: (v) => setState(() => _semestre = v),
                dropdownMenuEntries: [
                  for (final s in semestres) DropdownMenuEntry(value: s, label: s),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _motivo,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '¿Por qué te quieres unir?',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recibir avisos de reuniones'),
                value: _avisos,
                onChanged: (v) => setState(() => _avisos = v),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.send),
                label: const Text('Enviar inscripción'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
