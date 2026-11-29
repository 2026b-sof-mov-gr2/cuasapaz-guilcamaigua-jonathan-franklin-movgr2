import 'package:material_ui/material_ui.dart';

import '../models/club.dart';

const _diasCortos = ['', 'lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
const _diasLargos = [
  '',
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];
const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// Etiquetas de los ChoiceChip de días (índice 0 = lunes).
const diasChip = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];

const carreras = [
  'Software',
  'Computación',
  'Sistemas de Información',
  'Telecomunicaciones',
  'Electrónica y Automatización',
  'Electricidad',
  'Mecánica',
  'Civil',
  'Ingeniería Química',
  'Matemática',
  'Física',
];

const semestres = [
  '1.º', '2.º', '3.º', '4.º', '5.º', '6.º', '7.º', '8.º', '9.º', '10.º',
];

String _unirConY(List<String> partes) {
  if (partes.isEmpty) return '';
  if (partes.length == 1) return partes.first;
  return '${partes.sublist(0, partes.length - 1).join(', ')} y ${partes.last}';
}

String horaTexto(TimeOfDay h) =>
    '${h.hour.toString().padLeft(2, '0')}:${h.minute.toString().padLeft(2, '0')}';

/// «mar y jue, 16:00»
String horarioCorto(Club c) {
  final dias = [...c.dias]..sort();
  return '${_unirConY(dias.map((d) => _diasCortos[d]).toList())}, ${horaTexto(c.hora)}';
}

/// «Martes y jueves, 16:00»
String horarioLargo(Club c) {
  final dias = [...c.dias]..sort();
  final texto = _unirConY(dias.map((d) => _diasLargos[d]).toList());
  if (texto.isEmpty) return horaTexto(c.hora);
  return '${texto[0].toUpperCase()}${texto.substring(1)}, ${horaTexto(c.hora)}';
}

/// «hoy», «mañana» o el día corto de la próxima reunión.
String proximaReunion(Club c, [DateTime? ahora]) {
  final hoy = ahora ?? DateTime.now();
  for (var i = 0; i < 8; i++) {
    final dia = hoy.add(Duration(days: i));
    if (!c.dias.contains(dia.weekday)) continue;
    if (i == 0) {
      final minutosAhora = hoy.hour * 60 + hoy.minute;
      final minutosReunion = c.hora.hour * 60 + c.hora.minute;
      if (minutosReunion < minutosAhora) continue;
      return 'hoy';
    }
    if (i == 1) return 'mañana';
    return _diasCortos[dia.weekday];
  }
  return '—';
}

String mesCorto(DateTime d) => _meses[d.month - 1];

String fechaCorta(DateTime d) => '${d.day} ${_meses[d.month - 1]} ${d.year}';
