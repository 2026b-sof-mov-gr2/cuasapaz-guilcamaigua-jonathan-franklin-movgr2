import 'package:material_ui/material_ui.dart';

/// Categorías en las que se agrupan los clubes (FilterChip en Explorar).
enum Categoria {
  tecnologia('Tecnología', Icons.memory, Color(0xFFD7E3FF)),
  deportes('Deportes', Icons.sports_soccer, Color(0xFFCDEFD6)),
  arte('Arte', Icons.palette_outlined, Color(0xFFFFD9E2)),
  academico('Académico', Icons.school_outlined, Color(0xFFFFE6C2));

  const Categoria(this.etiqueta, this.icono, this.color);

  final String etiqueta;
  final IconData icono;

  /// Color de fondo del logo del club.
  final Color color;

  /// Logo que se usa si el club no elige uno.
  String get emojiPorDefecto => switch (this) {
        Categoria.tecnologia => '💡',
        Categoria.deportes => '🏅',
        Categoria.arte => '🎨',
        Categoria.academico => '📚',
      };
}

/// Un club o grupo estudiantil de la EPN.
class Club {
  const Club({
    required this.id,
    required this.nombre,
    required this.emoji,
    required this.categoria,
    required this.dias,
    required this.hora,
    required this.lugar,
    required this.cupos,
    required this.miembros,
    this.descripcion = '',
    this.inscripcionesAbiertas = true,
    this.administradoPorMi = false,
  });

  final String id;
  final String nombre;

  /// Logo del club (se usa un emoji como imagen).
  final String emoji;
  final Categoria categoria;

  /// Días de reunión: 1 = lunes … 6 = sábado (igual que [DateTime.weekday]).
  final List<int> dias;
  final TimeOfDay hora;
  final String lugar;
  final int cupos;
  final int miembros;
  final String descripcion;
  final bool inscripcionesAbiertas;
  final bool administradoPorMi;

  bool get lleno => miembros >= cupos;

  bool get aceptaInscripciones => inscripcionesAbiertas && !lleno;

  Club copyWith({
    String? id,
    String? nombre,
    String? emoji,
    Categoria? categoria,
    List<int>? dias,
    TimeOfDay? hora,
    String? lugar,
    int? cupos,
    int? miembros,
    String? descripcion,
    bool? inscripcionesAbiertas,
    bool? administradoPorMi,
  }) {
    return Club(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      emoji: emoji ?? this.emoji,
      categoria: categoria ?? this.categoria,
      dias: dias ?? this.dias,
      hora: hora ?? this.hora,
      lugar: lugar ?? this.lugar,
      cupos: cupos ?? this.cupos,
      miembros: miembros ?? this.miembros,
      descripcion: descripcion ?? this.descripcion,
      inscripcionesAbiertas:
          inscripcionesAbiertas ?? this.inscripcionesAbiertas,
      administradoPorMi: administradoPorMi ?? this.administradoPorMi,
    );
  }
}
