/// Inscripción de un estudiante a un club.
class Inscripcion {
  const Inscripcion({
    required this.id,
    required this.clubId,
    required this.nombre,
    required this.carrera,
    required this.semestre,
    required this.motivo,
    required this.recibirAvisos,
    required this.fecha,
  });

  final String id;
  final String clubId;
  final String nombre;
  final String carrera;
  final String semestre;
  final String motivo;
  final bool recibirAvisos;
  final DateTime fecha;

  Inscripcion copyWith({
    String? nombre,
    String? carrera,
    String? semestre,
    String? motivo,
    bool? recibirAvisos,
  }) {
    return Inscripcion(
      id: id,
      clubId: clubId,
      nombre: nombre ?? this.nombre,
      carrera: carrera ?? this.carrera,
      semestre: semestre ?? this.semestre,
      motivo: motivo ?? this.motivo,
      recibirAvisos: recibirAvisos ?? this.recibirAvisos,
      fecha: fecha,
    );
  }
}

/// Estudiante con la sesión iniciada.
class Usuario {
  const Usuario({
    required this.nombre,
    required this.carrera,
    required this.semestre,
    required this.correo,
  });

  final String nombre;
  final String carrera;
  final String semestre;
  final String correo;

  String get iniciales {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    return partes.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
