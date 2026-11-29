# EPN Clubes 🎓

**Aplicaciones Móviles · Escuela Politécnica Nacional (2026-B, GR2)**
Autor: Jonathan Franklin Cuasapaz Guilcamaigua

> Clubes y grupos estudiantiles de la EPN en una sola app.

---

## 📌 Descripción

En la universidad hay clubes de tecnología, deportes, arte y estudio, pero cada uno se
promociona por su cuenta (carteles, Instagram, grupos de WhatsApp). Un estudiante que
quiere unirse no sabe qué clubes existen, cuándo se reúnen ni a quién escribir; los cambios
de hora o de aula se avisan tarde y los líderes llevan la lista de miembros en hojas sueltas.

**EPN Clubes** es una aplicación móvil donde los estudiantes **exploran los clubes**, ven
**cuándo y dónde se reúnen** y **se inscriben con un formulario corto**. Los líderes
**crean su club**, actualizan horarios y saben quiénes son sus miembros.

Usuarios: estudiantes · líderes de club · Bienestar Estudiantil.

## 🎯 Objetivo

Centralizar en una sola app la información de los clubes estudiantiles de la EPN y
permitir el **CRUD completo** de dos entidades:

| Entidad | Crear | Leer | Actualizar | Eliminar |
|---|---|---|---|---|
| **Club** | Nuevo club (FAB) | Explorar / Detalle | Editar club | Eliminar club |
| **Inscripción** | Formulario «Unirme» | Mis clubes / Mis inscripciones | Editar inscripción | Salir del club (diálogo + Toast) |

El desarrollo se divide en dos partes:

| Carpeta | Parte | Alcance |
|---|---|---|
| [`Proyecto/`](Proyecto) | **Proyecto** | Las 11 interfaces de la app (sin funcionalidad, datos de ejemplo fijos). |
| [`Examen/`](Examen) | **Examen** | La app funcional: CRUD completo **en memoria** de clubes e inscripciones, con validaciones. |

## 🛠️ Tecnología

| | |
|---|---|
| Framework | **Flutter 3.50.1** (canal stable) · **Dart 3.14** |
| Diseño | **Material Design 3** (paquete `material_ui`), color principal azul `#2B5EA7` |
| Plataforma | Android (minSdk 24, compileSdk / targetSdk 36) |
| Código nativo | **Kotlin**: `MainActivity.kt` expone un `MethodChannel` para mostrar `android.widget.Toast` |
| Estado | `ChangeNotifier` + `InheritedNotifier` (sin paquetes externos), datos en listas en memoria |
| Idioma | Español (`GlobalMaterialLocalizations`, selector de hora en español) |
| IDE | Android Studio 2026.2 + plugins **Flutter** y **Dart** |
| Emulador | AVD *Medium Phone API 37* (1080×2400) |

> Desde Flutter 3.47, Material está desacoplado del framework: se importa
> `package:material_ui/material_ui.dart` en lugar de `package:flutter/material.dart`.

### Inventario de componentes (de la presentación)

| Elemento visual | Widget de Flutter | Pantallas |
|---|---|---|
| Estructura de cada pantalla | `Scaffold` | Todas |
| Barra superior con acciones | `AppBar` + `IconButton` | Todas |
| Buscador de clubes | `SearchBar` | Explorar |
| Filtros por categoría | `FilterChip` | Explorar |
| Lista de clubes | `ListView.builder` | Explorar |
| Tarjeta de club | `Card` + `ListTile` | Explorar, Mis clubes |
| Etiqueta «Abierto» / «Cupos llenos» | `Chip` | Explorar, Detalle |
| Pestañas Miembro / Administro | `TabBar` + `TabBarView` | Mis clubes |
| Botón «Crear club» | `FloatingActionButton.extended` | Explorar |
| Menú inferior | `NavigationBar` | Explorar, Mis clubes, Perfil |
| Logo del club y foto de perfil | `CircleAvatar` | Explorar, Mis clubes, Perfil |
| Miembros superpuestos | `Stack` + `CircleAvatar` | Detalle |
| Navegación | `Navigator.push` | Todas |
| Campos de texto | `TextFormField` (en un `Form`) | Login, Inscripción, Crear, Editar |
| Categoría, carrera, semestre | `DropdownMenu` | Inscripción, Crear, Editar |
| Días de reunión | `ChoiceChip` | Crear, Editar |
| Hora de reunión | `showTimePicker` | Crear, Editar |
| Inscripciones abiertas / avisos | `SwitchListTile` | Inscripción, Crear, Editar, Perfil |
| Logo del club | `InkWell` + imagen (emoji) | Crear, Editar |
| Formulario desde abajo | `showModalBottomSheet` | Inscripción |
| Cupos ocupados | `LinearProgressIndicator` | Detalle |
| Botón principal / secundario | `FilledButton` / `OutlinedButton`, `TextButton` | Login, Detalle, formularios, diálogos |
| Mantener presionada la tarjeta | `ListTile(onLongPress)` | Mis clubes |
| Confirmación antes de salir | `showDialog` + `AlertDialog` | Mis clubes |
| Mensaje de éxito del sistema | **Toast vía `MethodChannel`** (Kotlin) | Mis clubes |
| Aviso dibujado por Flutter | `SnackBar` (`ScaffoldMessenger`) | Editar (al guardar) |

## 📱 Pantallas

| # | Pantalla | Operación | Captura |
|---|---|---|---|
| 1 | Login | — | [ver](docs/capturas/login.png) |
| 2 | Explorar | Read | [ver](docs/capturas/explorar.png) |
| 3 | Detalle del club | Read | [ver](docs/capturas/detalle.png) |
| 4 | Inscripción (bottom sheet) | Create | [ver](docs/capturas/inscripcion.png) |
| 5 | Nuevo club | Create | [ver](docs/capturas/nuevo.png) |
| 6 | Selector de hora | — | [ver](docs/capturas/hora.png) |
| 7 | Mis clubes (Miembro / Administro) | Read | [ver](docs/capturas/misclubes.png) |
| 8 | Editar club | Update | [ver](docs/capturas/editar.png) |
| 9 | Confirmar salida | Delete | [ver](docs/capturas/dialogo.png) |
| 10 | Toast de éxito | — | [ver](docs/capturas/toast.png) |
| 11 | Perfil | — | [ver](docs/capturas/perfil.png) |

Mapa de navegación: `Login → Explorar` · `tarjeta → Detalle` · `Unirme → Inscripción` ·
`FAB → Nuevo club` · `campo Hora → Selector de hora` · `NavigationBar → Mis clubes / Perfil` ·
`tap (Administro) → Editar club` · `pulsación larga → Confirmar → Toast`.

## ✅ Examen: CRUD en memoria

La carpeta [`Examen/`](Examen) parte de las mismas interfaces y agrega el repositorio en
memoria `lib/state/app_state.dart` (`AppState`). Las pantallas lo leen con
`AppScope.of(context)` y se redibujan solas tras cada cambio. No hay base de datos: al
cerrar la app se recuperan los datos de ejemplo.

| Operación | Club | Inscripción |
|---|---|---|
| **Create** | «Crear club» → formulario validado → `crearClub()` → SnackBar «Club creado» | «Unirme» → bottom sheet validado → `inscribir()` (suma un miembro) |
| **Read** | Explorar (buscador + filtros), Detalle, Mis clubes › Administro | Mis clubes › Miembro, Perfil › Mis inscripciones, «Ya eres miembro» en Detalle |
| **Update** | Editar club → `actualizarClub()` → SnackBar «Cambios guardados · DESHACER» | «Mi inscripción» / tocar una inscripción → `actualizarInscripcion()` |
| **Delete** | 🗑 en Editar club → AlertDialog → `eliminarClub()` → **Toast** «Club eliminado» | Pulsación larga › «¿Salir del club?» → `cancelarInscripcion()` → **Toast** |

Validaciones: correo `@epn.edu.ec` y contraseña de 6 caracteres o más; nombre de club
sin repetir; categoría, días, hora y lugar obligatorios; cupos entre 1 y 500 y nunca menos
que los miembros actuales; motivo de inscripción de 10 caracteres o más; no se puede
entrar a clubes llenos o cerrados. Los contadores del perfil (clubes, administro,
reuniones por semana) se calculan del estado.

Pruebas automáticas (`Examen/test`): 5 pruebas unitarias del CRUD y 1 prueba de widget
del login (`flutter test`: 6/6 correctas).

| Login validado | Crear club validado | Club creado | Inscripción creada | Editar inscripción |
|---|---|---|---|---|
| ![](docs/capturas/examen/login_validacion.png) | ![](docs/capturas/examen/crear_club_validacion.png) | ![](docs/capturas/examen/club_creado.png) | ![](docs/capturas/examen/inscripcion_creada.png) | ![](docs/capturas/examen/inscripcion_editar.png) |
| **Salir + Toast** | **Club editado + DESHACER** | **Eliminar club** | **Club eliminado + Toast** | **Mis inscripciones** |
| ![](docs/capturas/examen/salir_toast.png) | ![](docs/capturas/examen/club_editado_deshacer.png) | ![](docs/capturas/examen/eliminar_club.png) | ![](docs/capturas/examen/club_eliminado_toast.png) | ![](docs/capturas/examen/mis_inscripciones.png) |

## 📂 Contenido del repositorio

```
.
├── README.md                ← este documento
├── docs/capturas/           ← capturas de las pantallas en el emulador (examen/ = CRUD)
├── Proyecto/                ← Parte 1: interfaces (no funcionales)
    ├── android/             ← proyecto Android (Gradle Kotlin DSL)
    │   └── app/src/main/kotlin/ec/edu/epn/epn_clubes/MainActivity.kt   ← MethodChannel del Toast
    ├── lib/
    │   ├── main.dart        ← MaterialApp, tema y localización
    │   ├── data/            ← datos de ejemplo
    │   ├── models/          ← Club, Inscripcion, Usuario
    │   ├── screens/         ← las 11 pantallas
    │   ├── services/        ← ToastService (MethodChannel)
    │   ├── theme/           ← tema Material 3
    │   ├── utils/           ← formatos de horario y listas
    │   └── widgets/         ← ClubCard, ClubAvatar, EstadoChip, AvatarStack…
    ├── test/                ← prueba de widget
    └── video/EPN_Clubes_Proyecto_interfaces.mp4
└── Examen/                  ← Parte 2: CRUD funcional en memoria (misma estructura)
    ├── lib/state/app_state.dart   ← AppState (CRUD) + AppScope (InheritedNotifier)
    ├── lib/screens/         ← pantallas conectadas al estado y con validaciones
    ├── test/                ← pruebas del CRUD y del login
    └── video/EPN_Clubes_Examen_CRUD.mp4
```

## ▶️ Cómo abrir y ejecutar

### Requisitos

1. **Flutter SDK 3.50+** (stable) en el `PATH`: <https://docs.flutter.dev/get-started/install/windows/mobile>
2. **Android Studio** con el **Android SDK 36**, *Android SDK Command-line Tools* y el **NDK 28.2.13676358**
   (Flutter lo pide al compilar).
3. Plugins **Flutter** y **Dart** en Android Studio (*Settings → Plugins → Marketplace*).
4. Un emulador Android (por ejemplo *Medium Phone API 37*) o un teléfono con depuración USB.

Comprobar el entorno con:

```powershell
flutter doctor
```

### Clonar

```powershell
git clone https://github.com/2026b-sof-mov-gr2/cuasapaz-guilcamaigua-jonathan-franklin-movgr2.git
cd cuasapaz-guilcamaigua-jonathan-franklin-movgr2
```

### Opción A · Android Studio

1. *File → Open…* y seleccionar la carpeta **`Proyecto`** o **`Examen`** (no la raíz del repositorio).
2. Si aparece el aviso, pulsar **Pub get** (o ejecutar `flutter pub get`).
3. En *Device Manager* iniciar el emulador.
4. Elegir `main.dart` como configuración y pulsar **Run ▶** (`Shift + F10`).

### Opción B · Terminal

```powershell
cd Examen        # o: cd Proyecto
flutter pub get
flutter run
```

Para el Examen se puede ingresar con cualquier correo `@epn.edu.ec` y una contraseña de
6 caracteres o más (por ejemplo `estudiante@epn.edu.ec` / `clave123`).

### Notas

- **Rutas con tildes** (por ejemplo `Apps Móviles`): el modo *debug* funciona (se agregó
  `android.overridePathCheck=true` en `android/gradle.properties`), pero la compilación
  **release** falla al generar el código AOT. Para un APK release, compilar desde una ruta
  sin tildes o crear una unidad virtual con `subst R: "<ruta del repositorio>"` y luego
  ejecutar `flutter build apk --release` dentro de `R:\Proyecto` o `R:\Examen`.
- Pruebas: `flutter test` · Análisis estático: `flutter analyze`.

## 🎬 Videos

| Parte | Contenido | Archivo |
|---|---|---|
| Proyecto | Recorrido por las 11 interfaces en el emulador de Android Studio | [`Proyecto/video/EPN_Clubes_Proyecto_interfaces.mp4`](Proyecto/video/EPN_Clubes_Proyecto_interfaces.mp4) |
| Examen | Funcionamiento del CRUD en el emulador: login validado → buscar/filtrar → crear club → inscribirse → editar inscripción → salir del club (Toast) → editar club (DESHACER) → eliminar club (Toast) → perfil y cerrar sesión | [`Examen/video/EPN_Clubes_Examen_CRUD.mp4`](Examen/video/EPN_Clubes_Examen_CRUD.mp4) |

## 📄 Créditos

Diseño basado en la presentación *«EPN Clubes · De la servilleta a la IA: Arquitectura de
Componentes Visuales»* (Fase 1: la servilleta, Fase 2: el inventario técnico, Fase 3: síntesis con IA).
