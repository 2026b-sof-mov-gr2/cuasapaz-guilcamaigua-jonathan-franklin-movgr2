import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:epn_clubes/models/club.dart';
import 'package:epn_clubes/state/app_state.dart';

Club _clubNuevo() => const Club(
      id: '',
      nombre: 'Club de Cine',
      emoji: '🎬',
      categoria: Categoria.arte,
      dias: [1, 3],
      hora: TimeOfDay(hour: 16, minute: 0),
      lugar: 'Aula 12',
      cupos: 20,
      miembros: 0,
    );

void main() {
  group('CRUD de Club', () {
    test('crear, leer, actualizar y eliminar', () {
      final estado = AppState();
      final total = estado.clubes.length;

      final club = estado.crearClub(_clubNuevo());
      expect(estado.clubes.length, total + 1);
      expect(club.id, isNotEmpty);
      expect(club.administradoPorMi, isTrue);
      expect(estado.clubPorId(club.id)?.nombre, 'Club de Cine');

      estado.actualizarClub(club.copyWith(lugar: 'Teatro Politécnico', cupos: 40));
      expect(estado.clubPorId(club.id)?.lugar, 'Teatro Politécnico');
      expect(estado.clubPorId(club.id)?.cupos, 40);

      estado.eliminarClub(club.id);
      expect(estado.clubPorId(club.id), isNull);
      expect(estado.clubes.length, total);
    });

    test('buscar por texto y categoría', () {
      final estado = AppState();
      expect(estado.buscarClubes(texto: 'robót').single.id, 'robotica');
      expect(
        estado.buscarClubes(categoria: Categoria.deportes).every((c) => c.categoria == Categoria.deportes),
        isTrue,
      );
      expect(estado.buscarClubes(texto: 'xyz'), isEmpty);
    });

    test('eliminar un club borra sus inscripciones', () {
      final estado = AppState();
      expect(estado.esMiembro('robotica'), isTrue);
      estado.eliminarClub('robotica');
      expect(estado.esMiembro('robotica'), isFalse);
    });
  });

  group('CRUD de Inscripción', () {
    test('inscribir suma un miembro y salir lo resta', () {
      final estado = AppState();
      final antes = estado.clubPorId('programacion')!.miembros;

      estado.inscribir(
        clubId: 'programacion',
        nombre: 'Jonathan Cuasapaz',
        carrera: 'Software',
        semestre: '7.º',
        motivo: 'Quiero entrenar para la ICPC',
        recibirAvisos: true,
      );
      expect(estado.esMiembro('programacion'), isTrue);
      expect(estado.clubPorId('programacion')!.miembros, antes + 1);

      final insc = estado.inscripcionDe('programacion')!;
      estado.actualizarInscripcion(insc.copyWith(semestre: '8.º', recibirAvisos: false));
      expect(estado.inscripcionDe('programacion')!.semestre, '8.º');
      expect(estado.inscripcionDe('programacion')!.recibirAvisos, isFalse);

      estado.cancelarInscripcion('programacion');
      expect(estado.esMiembro('programacion'), isFalse);
      expect(estado.clubPorId('programacion')!.miembros, antes);
    });

    test('no permite inscribirse en un club lleno', () {
      final estado = AppState();
      estado.inscribir(
        clubId: 'futbol',
        nombre: 'Jonathan Cuasapaz',
        carrera: 'Software',
        semestre: '7.º',
        motivo: 'Me gusta el fútbol sala',
        recibirAvisos: true,
      );
      expect(estado.esMiembro('futbol'), isFalse);
    });
  });
}
