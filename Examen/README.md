# EPN Clubes · Examen (CRUD en memoria)

Segunda parte del desarrollo: las mismas 11 interfaces del [Proyecto](../Proyecto), ahora
**funcionales**, con el **CRUD completo en memoria** de clubes e inscripciones.

- Video del funcionamiento: [`video/EPN_Clubes_Examen_CRUD.mp4`](video/EPN_Clubes_Examen_CRUD.mp4)
- Documentación completa: [README principal](../README.md)

## ¿Cómo funciona el CRUD en memoria?

`lib/state/app_state.dart` define `AppState` (un `ChangeNotifier`) que guarda los datos en
dos listas de Dart. Se comparte con todas las pantallas mediante `AppScope`
(`InheritedNotifier`): cuando una operación cambia los datos llama a `notifyListeners()` y
todas las pantallas que leen el estado se redibujan. No hay base de datos ni servidor:
**al cerrar la app los datos vuelven a los de ejemplo**.

| Operación | Club | Inscripción |
|---|---|---|
| **Create** | `crearClub()` · FAB «Crear club» | `inscribir()` · botón «Unirme» (bottom sheet) |
| **Read** | `clubes`, `buscarClubes()`, `clubPorId()` · Explorar, Detalle, Mis clubes › Administro | `inscripciones`, `inscripcionDe()` · Mis clubes › Miembro, Perfil › Mis inscripciones |
| **Update** | `actualizarClub()` · Editar club (SnackBar con DESHACER) | `actualizarInscripcion()` · «Mi inscripción» o tocar una inscripción |
| **Delete** | `eliminarClub()` · ícono 🗑 en Editar club (diálogo + Toast) | `cancelarInscripcion()` · pulsación larga › «Salir» (diálogo + Toast) |

Reglas y validaciones:

- Login: solo correos `@epn.edu.ec` y contraseña de 6 caracteres o más.
- Club: nombre de 3 letras o más y sin repetir, categoría, al menos un día, hora, lugar
  y cupos entre 1 y 500 (nunca menos que los miembros actuales).
- Inscripción: nombre, carrera, semestre y un motivo de 10 caracteres o más.
- Al inscribirse el club suma un miembro y al salir lo resta; no se puede entrar a un
  club con cupos llenos o inscripciones cerradas.
- Eliminar un club borra también sus inscripciones.
- El perfil calcula los clubes, los clubes administrados y las reuniones por semana.

## Ejecutar

```powershell
cd Examen
flutter pub get
flutter run
```

O abrir la carpeta `Examen` en Android Studio (con los plugins Flutter y Dart),
elegir el emulador y pulsar **Run ▶**.

Pruebas del CRUD (`test/app_state_test.dart`) y del login (`test/widget_test.dart`):

```powershell
flutter test
```
