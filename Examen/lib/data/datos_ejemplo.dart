import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../models/inscripcion.dart';

/// Datos estáticos para maquetar las interfaces.

const usuarioDemo = Usuario(
  nombre: 'Jonathan Cuasapaz',
  carrera: 'Ingeniería de Software',
  semestre: '7.º',
  correo: 'usuario@epn.edu.ec',
);

const clubesDemo = <Club>[
  Club(
    id: 'robotica',
    nombre: 'Club de Robótica',
    emoji: '🤖',
    categoria: Categoria.tecnologia,
    dias: [2, 4],
    hora: TimeOfDay(hour: 16, minute: 0),
    lugar: 'Edificio de Eléctrica, laboratorio 3',
    cupos: 60,
    miembros: 48,
    descripcion:
        'Diseñamos y programamos robots con Arduino y ROS. Participamos en '
        'concursos nacionales de robótica cada semestre.',
  ),
  Club(
    id: 'ajedrez',
    nombre: 'Club de Ajedrez',
    emoji: '♟️',
    categoria: Categoria.academico,
    dias: [5],
    hora: TimeOfDay(hour: 13, minute: 0),
    lugar: 'Biblioteca central, sala 2',
    cupos: 30,
    miembros: 22,
    descripcion:
        'Partidas rápidas, análisis de aperturas y torneos internos para '
        'todos los niveles.',
  ),
  Club(
    id: 'futbol',
    nombre: 'Fútbol sala mixto',
    emoji: '⚽',
    categoria: Categoria.deportes,
    dias: [6],
    hora: TimeOfDay(hour: 9, minute: 0),
    lugar: 'Coliseo de la EPN',
    cupos: 30,
    miembros: 30,
    descripcion: 'Entrenamientos y partidos amistosos entre facultades.',
  ),
  Club(
    id: 'fotografia',
    nombre: 'Club de Fotografía',
    emoji: '📷',
    categoria: Categoria.arte,
    dias: [2, 4],
    hora: TimeOfDay(hour: 16, minute: 0),
    lugar: 'Aula 12',
    cupos: 25,
    miembros: 15,
    administradoPorMi: true,
    descripcion:
        'Salidas fotográficas por el campus y Quito, edición y exposiciones.',
  ),
  Club(
    id: 'musica',
    nombre: 'Club de Música',
    emoji: '🎸',
    categoria: Categoria.arte,
    dias: [1],
    hora: TimeOfDay(hour: 17, minute: 0),
    lugar: 'Teatro Politécnico',
    cupos: 40,
    miembros: 26,
    descripcion: 'Ensambles, jam sessions y presentaciones en eventos de la Poli.',
  ),
  Club(
    id: 'programacion',
    nombre: 'Programación competitiva',
    emoji: '💻',
    categoria: Categoria.tecnologia,
    dias: [3],
    hora: TimeOfDay(hour: 15, minute: 0),
    lugar: 'Laboratorio de Sistemas, piso 2',
    cupos: 35,
    miembros: 28,
    descripcion: 'Entrenamiento para maratones de programación tipo ICPC.',
  ),
];

final inscripcionesDemo = <Inscripcion>[
  Inscripcion(
    id: 'i1',
    clubId: 'robotica',
    nombre: usuarioDemo.nombre,
    carrera: 'Software',
    semestre: '7.º',
    motivo: 'Quiero aprender a programar Arduino',
    recibirAvisos: true,
    fecha: DateTime(2026, 8, 20),
  ),
  Inscripcion(
    id: 'i2',
    clubId: 'ajedrez',
    nombre: usuarioDemo.nombre,
    carrera: 'Software',
    semestre: '7.º',
    motivo: 'Mejorar mi juego y participar en torneos',
    recibirAvisos: true,
    fecha: DateTime(2026, 10, 3),
  ),
  Inscripcion(
    id: 'i3',
    clubId: 'musica',
    nombre: usuarioDemo.nombre,
    carrera: 'Software',
    semestre: '7.º',
    motivo: 'Toco guitarra y quiero tocar en grupo',
    recibirAvisos: false,
    fecha: DateTime(2026, 9, 15),
  ),
];

Club clubPorId(String id) => clubesDemo.firstWhere((c) => c.id == id);

/// Logos disponibles para un club.
const emojisLogo = [
  '🤖', '💻', '🛰️', '🔬', '🧪', '🧠', '♟️', '📚',
  '⚽', '🏀', '🏐', '🏃', '📷', '🎸', '🎭', '🎬',
  '🎨', '🎮', '🌱', '🚀',
];
