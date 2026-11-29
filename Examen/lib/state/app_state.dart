import 'package:material_ui/material_ui.dart';

import '../data/datos_ejemplo.dart';
import '../models/club.dart';
import '../models/inscripcion.dart';

/// Repositorio **en memoria** de la aplicación.
///
/// Guarda los clubes y las inscripciones en listas de Dart (no hay base de
/// datos ni servidor): al cerrar la app, los datos vuelven a los de ejemplo.
/// Implementa el CRUD de las dos entidades y avisa a la interfaz de cada
/// cambio con [notifyListeners].
class AppState extends ChangeNotifier {
  AppState()
      : _clubes = [...clubesDemo],
        _inscripciones = [...inscripcionesDemo];

  final List<Club> _clubes;
  final List<Inscripcion> _inscripciones;
  int _secuencia = 100;

  String _nuevoId(String prefijo) => '$prefijo${_secuencia++}';

  // ---------------------------------------------------------------------------
  // Sesión y preferencias
  // ---------------------------------------------------------------------------

  Usuario _usuario = usuarioDemo;
  bool avisosReuniones = true;
  bool perfilVisible = true;

  Usuario get usuario => _usuario;

  void iniciarSesion(String correo) {
    _usuario = Usuario(
      nombre: usuarioDemo.nombre,
      carrera: usuarioDemo.carrera,
      semestre: usuarioDemo.semestre,
      correo: correo.trim().toLowerCase(),
    );
    notifyListeners();
  }

  void cambiarAvisos(bool valor) {
    avisosReuniones = valor;
    notifyListeners();
  }

  void cambiarPerfilVisible(bool valor) {
    perfilVisible = valor;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // CRUD · Club
  // ---------------------------------------------------------------------------

  /// R: todos los clubes.
  List<Club> get clubes => List.unmodifiable(_clubes);

  /// R: clubes filtrados por texto (nombre, lugar o categoría) y categoría.
  List<Club> buscarClubes({String texto = '', Categoria? categoria}) {
    final q = texto.trim().toLowerCase();
    return _clubes.where((c) {
      final coincideCategoria = categoria == null || c.categoria == categoria;
      final coincideTexto = q.isEmpty ||
          c.nombre.toLowerCase().contains(q) ||
          c.lugar.toLowerCase().contains(q) ||
          c.categoria.etiqueta.toLowerCase().contains(q);
      return coincideCategoria && coincideTexto;
    }).toList();
  }

  /// R: un club por su id (o `null` si fue eliminado).
  Club? clubPorId(String id) {
    for (final c in _clubes) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// R: clubes que administra el usuario.
  List<Club> get clubesAdministrados =>
      _clubes.where((c) => c.administradoPorMi).toList();

  /// C: crea un club; el usuario queda como administrador.
  Club crearClub(Club datos) {
    final nuevo = datos.copyWith(
      id: _nuevoId('club'),
      miembros: 0,
      administradoPorMi: true,
    );
    _clubes.insert(0, nuevo);
    notifyListeners();
    return nuevo;
  }

  /// U: reemplaza los datos de un club existente.
  void actualizarClub(Club club) {
    final i = _clubes.indexWhere((c) => c.id == club.id);
    if (i == -1) return;
    _clubes[i] = club;
    notifyListeners();
  }

  /// D: elimina un club y las inscripciones asociadas.
  void eliminarClub(String id) {
    _clubes.removeWhere((c) => c.id == id);
    _inscripciones.removeWhere((i) => i.clubId == id);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // CRUD · Inscripción
  // ---------------------------------------------------------------------------

  /// R: inscripciones del usuario (más recientes primero).
  List<Inscripcion> get inscripciones {
    final lista = [..._inscripciones]..sort((a, b) => b.fecha.compareTo(a.fecha));
    return List.unmodifiable(lista);
  }

  Inscripcion? inscripcionDe(String clubId) {
    for (final i in _inscripciones) {
      if (i.clubId == clubId) return i;
    }
    return null;
  }

  bool esMiembro(String clubId) => inscripcionDe(clubId) != null;

  /// C: inscribe al usuario en un club (suma un miembro).
  void inscribir({
    required String clubId,
    required String nombre,
    required String carrera,
    required String semestre,
    required String motivo,
    required bool recibirAvisos,
  }) {
    final club = clubPorId(clubId);
    if (club == null || esMiembro(clubId) || !club.aceptaInscripciones) return;
    _inscripciones.add(
      Inscripcion(
        id: _nuevoId('insc'),
        clubId: clubId,
        nombre: nombre.trim(),
        carrera: carrera,
        semestre: semestre,
        motivo: motivo.trim(),
        recibirAvisos: recibirAvisos,
        fecha: DateTime.now(),
      ),
    );
    _reemplazarClub(club.copyWith(miembros: club.miembros + 1));
    notifyListeners();
  }

  /// U: modifica los datos de una inscripción.
  void actualizarInscripcion(Inscripcion inscripcion) {
    final i = _inscripciones.indexWhere((x) => x.id == inscripcion.id);
    if (i == -1) return;
    _inscripciones[i] = inscripcion;
    notifyListeners();
  }

  /// D: el usuario sale del club (resta un miembro).
  void cancelarInscripcion(String clubId) {
    final antes = _inscripciones.length;
    _inscripciones.removeWhere((i) => i.clubId == clubId);
    final club = clubPorId(clubId);
    if (club != null && _inscripciones.length < antes && club.miembros > 0) {
      _reemplazarClub(club.copyWith(miembros: club.miembros - 1));
    }
    notifyListeners();
  }

  void _reemplazarClub(Club club) {
    final i = _clubes.indexWhere((c) => c.id == club.id);
    if (i != -1) _clubes[i] = club;
  }

  /// Reuniones por semana de los clubes del usuario.
  int get reunionesPorSemana => _inscripciones
      .map((i) => clubPorId(i.clubId)?.dias.length ?? 0)
      .fold(0, (a, b) => a + b);
}

/// Expone [AppState] a todo el árbol de widgets y reconstruye
/// a los que dependen de él cuando cambia.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState estado, required super.child})
      : super(notifier: estado);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Acceso sin suscribirse a cambios (para callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
