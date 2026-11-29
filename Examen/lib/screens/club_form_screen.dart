import 'package:material_ui/material_ui.dart';

import '../data/datos_ejemplo.dart';
import '../models/club.dart';
import '../services/toast_service.dart';
import '../state/app_state.dart';
import '../utils/formato.dart';
import '../widgets/club_widgets.dart';

/// 5 · Nuevo club (Create) · 8 · Editar club (Update) · Eliminar club (Delete).
/// TextFormField · DropdownMenu · ChoiceChip · showTimePicker (6) ·
/// SwitchListTile · InkWell (logo) · SnackBar con DESHACER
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
  bool _intentoGuardar = false;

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
    FocusScope.of(context).unfocus();
    setState(() => _intentoGuardar = true);
    final formularioOk = _formKey.currentState!.validate();
    if (!formularioOk || _categoria == null || _dias.isEmpty || _hora == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revisa los campos marcados en rojo')),
      );
      return;
    }

    final estado = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final datos = Club(
      id: widget.club?.id ?? '',
      nombre: _nombre.text.trim(),
      emoji: _emoji ?? _categoria!.emojiPorDefecto,
      categoria: _categoria!,
      dias: _dias.toList()..sort(),
      hora: _hora!,
      lugar: _lugar.text.trim(),
      cupos: int.parse(_cupos.text.trim()),
      miembros: widget.club?.miembros ?? 0,
      descripcion: _descripcion.text.trim(),
      inscripcionesAbiertas: _abiertas,
      administradoPorMi: true,
    );

    if (widget.esEdicion) {
      final anterior = widget.club!;
      estado.actualizarClub(datos);
      Navigator.of(context).pop();
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Cambios guardados'),
          persist: false,
          action: SnackBarAction(
            label: 'DESHACER',
            onPressed: () => estado.actualizarClub(anterior),
          ),
        ),
      );
    } else {
      final nuevo = estado.crearClub(datos);
      Navigator.of(context).pop();
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(content: Text('Club «${nuevo.nombre}» creado')),
      );
    }
  }

  Future<void> _eliminar() async {
    final club = widget.club!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('¿Eliminar club?'),
        content: Text(
          'Se eliminará «${club.nombre}» y las inscripciones de sus miembros. '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    AppScope.read(context).eliminarClub(club.id);
    Navigator.of(context).popUntil((r) => r.isFirst);
    await ToastService.mostrar('Club eliminado');
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final miembrosActuales = widget.club?.miembros ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Cerrar',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.esEdicion ? 'Editar club' : 'Nuevo club'),
        actions: [
          if (widget.esEdicion)
            IconButton(
              tooltip: 'Eliminar club',
              icon: Icon(Icons.delete_outline, color: s.error),
              onPressed: _eliminar,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _intentoGuardar ? AutovalidateMode.always : AutovalidateMode.disabled,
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
              maxLength: 40,
              validator: (v) {
                final nombre = (v ?? '').trim();
                if (nombre.length < 3) return 'El nombre debe tener al menos 3 letras';
                final repetido = AppScope.read(context).clubes.any(
                      (c) => c.id != widget.club?.id && c.nombre.toLowerCase() == nombre.toLowerCase(),
                    );
                return repetido ? 'Ya existe un club con ese nombre' : null;
              },
              decoration: const InputDecoration(
                labelText: 'Nombre del club',
                prefixIcon: Icon(Icons.badge_outlined),
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            DropdownMenu<Categoria>(
              expandedInsets: EdgeInsets.zero,
              requestFocusOnTap: false,
              label: const Text('Categoría'),
              leadingIcon: const Icon(Icons.category_outlined),
              initialSelection: _categoria,
              errorText: _intentoGuardar && _categoria == null ? 'Elige una categoría' : null,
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
            if (_intentoGuardar && _dias.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text('Elige al menos un día', style: TextStyle(color: s.error, fontSize: 12)),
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
                    validator: (_) => _hora == null ? 'Elige la hora' : null,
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
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null || n < 1) return 'Número > 0';
                      if (n > 500) return 'Máximo 500';
                      if (n < miembrosActuales) return 'Mín. $miembrosActuales';
                      return null;
                    },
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
              validator: (v) => (v ?? '').trim().length < 3 ? 'Indica dónde se reúnen' : null,
              decoration: const InputDecoration(
                labelText: 'Lugar',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descripcion,
              maxLines: 3,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                alignLabelWithHint: true,
              ),
            ),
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
