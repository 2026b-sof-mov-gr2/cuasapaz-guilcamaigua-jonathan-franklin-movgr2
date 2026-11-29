import 'package:material_ui/material_ui.dart';

import '../data/datos_ejemplo.dart';
import '../models/club.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';

/// 5 · Nuevo club (Create) y 8 · Editar club (Update).
/// TextFormField · DropdownMenu · ChoiceChip · showTimePicker (6) ·
/// SwitchListTile · InkWell (logo) · SnackBar
class ClubFormScreen extends StatefulWidget {
  const ClubFormScreen({super.key, this.club});

  /// Club a editar; `null` para crear uno nuevo.
  final Club? club;

  bool get esEdicion => club != null;

  @override
  State<ClubFormScreen> createState() => _ClubFormScreenState();
}

class _ClubFormScreenState extends State<ClubFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _lugar;
  late final TextEditingController _cupos;
  late final TextEditingController _descripcion;
  late final TextEditingController _horaCtrl;
  Categoria? _categoria;
  late Set<int> _dias;
  TimeOfDay? _hora;
  late bool _abiertas;
  String? _emoji;

  @override
  void initState() {
    super.initState();
    final c = widget.club;
    _nombre = TextEditingController(text: c?.nombre ?? '');
    _lugar = TextEditingController(text: c?.lugar ?? '');
    _cupos = TextEditingController(text: c?.cupos.toString() ?? '30');
    _descripcion = TextEditingController(text: c?.descripcion ?? '');
    _hora = c?.hora;
    _horaCtrl = TextEditingController(text: c == null ? '' : horaTexto(c.hora));
    _categoria = c?.categoria;
    _dias = {...?c?.dias};
    _abiertas = c?.inscripcionesAbiertas ?? true;
    _emoji = c?.emoji;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _lugar.dispose();
    _cupos.dispose();
    _descripcion.dispose();
    _horaCtrl.dispose();
    super.dispose();
  }

  /// 6 · Selector de hora — showTimePicker → TimePickerDialog
  Future<void> _elegirHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: _hora ?? const TimeOfDay(hour: 16, minute: 0),
      helpText: 'Seleccionar hora',
    );
    if (hora != null) {
      setState(() {
        _hora = hora;
        _horaCtrl.text = horaTexto(hora);
      });
    }
  }

  Future<void> _cambiarLogo() async {
    final emoji = await elegirLogo(context, emojisLogo);
    if (emoji != null) setState(() => _emoji = emoji);
  }

  void _guardar() {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(widget.esEdicion ? 'Cambios guardados' : 'Club creado'),
        persist: false,
        action: widget.esEdicion ? SnackBarAction(label: 'DESHACER', onPressed: () {}) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Cerrar',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.esEdicion ? 'Editar club' : 'Nuevo club'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 32 + MediaQuery.paddingOf(context).bottom),
          children: [
            _SelectorLogo(
              emoji: _emoji,
              color: _categoria?.color ?? s.primaryContainer,
              titulo: widget.esEdicion ? widget.club!.nombre : 'Agregar logo',
              subtitulo: widget.esEdicion ? 'Toca el logo para cambiarlo' : 'Opcional, formato cuadrado',
              onTap: _cambiarLogo,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre del club',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 16),
            DropdownMenu<Categoria>(
              expandedInsets: EdgeInsets.zero,
              requestFocusOnTap: false,
              label: const Text('Categoría'),
              leadingIcon: const Icon(Icons.category_outlined),
              initialSelection: _categoria,
              onSelected: (v) => setState(() => _categoria = v),
              dropdownMenuEntries: [
                for (final c in Categoria.values)
                  DropdownMenuEntry(value: c, label: c.etiqueta, leadingIcon: Icon(c.icono)),
              ],
            ),
            const SizedBox(height: 20),
            Text('Días de reunión', style: t.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var d = 1; d <= 6; d++)
                  ChoiceChip(
                    label: Text(diasChip[d - 1]),
                    selected: _dias.contains(d),
                    onSelected: (sel) => setState(() => sel ? _dias.add(d) : _dias.remove(d)),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _horaCtrl,
                    readOnly: true,
                    onTap: _elegirHora,
                    decoration: const InputDecoration(
                      labelText: 'Hora',
                      hintText: '--:--',
                      prefixIcon: Icon(Icons.schedule),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _cupos,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Cupos',
                      prefixIcon: Icon(Icons.people_outline),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lugar,
              decoration: const InputDecoration(
                labelText: 'Lugar',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descripcion,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Inscripciones abiertas'),
              subtitle: const Text('Los estudiantes pueden unirse desde Explorar'),
              value: _abiertas,
              onChanged: (v) => setState(() => _abiertas = v),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _guardar,
              child: Text(widget.esEdicion ? 'Guardar cambios' : 'Crear club'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo del club — InkWell + imagen.
class _SelectorLogo extends StatelessWidget {
  const _SelectorLogo({
    required this.emoji,
    required this.color,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  final String? emoji;
  final Color color;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: s.outlineVariant),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: emoji == null ? s.surfaceContainerHighest : color,
              child: emoji == null
                  ? Icon(Icons.add_a_photo_outlined, color: s.onSurfaceVariant)
                  : Text(emoji!, style: const TextStyle(fontSize: 32)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitulo, style: t.textTheme.bodySmall?.copyWith(color: s.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.edit_outlined, color: s.primary),
          ],
        ),
      ),
    );
  }
}
