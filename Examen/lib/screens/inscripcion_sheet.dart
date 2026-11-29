import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../models/inscripcion.dart';
import '../state/app_state.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';

/// Abre el formulario de inscripción desde abajo (showModalBottomSheet).
/// Si se pasa [inscripcion], el formulario sirve para editarla (Update).
Future<void> mostrarInscripcion(BuildContext context, Club club, {Inscripcion? inscripcion}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => InscripcionSheet(club: club, inscripcion: inscripcion),
  );
}

/// 4 · Inscripción (Create / Update) — showModalBottomSheet · DropdownMenu · SwitchListTile
class InscripcionSheet extends StatefulWidget {
  const InscripcionSheet({super.key, required this.club, this.inscripcion});

  final Club club;
  final Inscripcion? inscripcion;

  bool get esEdicion => inscripcion != null;

  @override
  State<InscripcionSheet> createState() => _InscripcionSheetState();
}

class _InscripcionSheetState extends State<InscripcionSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _motivo;
  String? _carrera;
  String? _semestre;
  late bool _avisos;
  bool _intentoEnviar = false;

  @override
  void initState() {
    super.initState();
    final i = widget.inscripcion;
    final u = AppScope.read(context).usuario;
    _nombre = TextEditingController(text: i?.nombre ?? u.nombre);
    _motivo = TextEditingController(text: i?.motivo ?? '');
    _carrera = i?.carrera ?? 'Software';
    _semestre = i?.semestre ?? u.semestre;
    _avisos = i?.recibirAvisos ?? true;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _motivo.dispose();
    super.dispose();
  }

  void _enviar() {
    setState(() => _intentoEnviar = true);
    if (!_formKey.currentState!.validate() || _carrera == null || _semestre == null) return;

    final estado = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    if (widget.esEdicion) {
      estado.actualizarInscripcion(
        widget.inscripcion!.copyWith(
          nombre: _nombre.text.trim(),
          carrera: _carrera,
          semestre: _semestre,
          motivo: _motivo.text.trim(),
          recibirAvisos: _avisos,
        ),
      );
    } else {
      estado.inscribir(
        clubId: widget.club.id,
        nombre: _nombre.text,
        carrera: _carrera!,
        semestre: _semestre!,
        motivo: _motivo.text,
        recibirAvisos: _avisos,
      );
    }
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          widget.esEdicion ? 'Inscripción actualizada' : '¡Te uniste a ${widget.club.nombre}!',
        ),
      ),
    );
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
          autovalidateMode: _intentoEnviar ? AutovalidateMode.always : AutovalidateMode.disabled,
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
                      widget.esEdicion ? 'Mi inscripción · ${widget.club.nombre}' : 'Unirme a ${widget.club.nombre}',
                      style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nombre,
                textCapitalization: TextCapitalization.words,
                validator: (v) => (v ?? '').trim().length < 3 ? 'Escribe tu nombre completo' : null,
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
                errorText: _intentoEnviar && _carrera == null ? 'Elige tu carrera' : null,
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
                errorText: _intentoEnviar && _semestre == null ? 'Elige tu semestre' : null,
                onSelected: (v) => setState(() => _semestre = v),
                dropdownMenuEntries: [
                  for (final s in semestres) DropdownMenuEntry(value: s, label: s),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _motivo,
                maxLines: 3,
                maxLength: 200,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => (v ?? '').trim().length < 10
                    ? 'Cuéntanos un poco más (mínimo 10 caracteres)'
                    : null,
                decoration: const InputDecoration(
                  labelText: '¿Por qué te quieres unir?',
                  alignLabelWithHint: true,
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recibir avisos de reuniones'),
                value: _avisos,
                onChanged: (v) => setState(() => _avisos = v),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _enviar,
                icon: Icon(widget.esEdicion ? Icons.save_outlined : Icons.send),
                label: Text(widget.esEdicion ? 'Guardar inscripción' : 'Enviar inscripción'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
