# EPN Clubes · Proyecto (interfaces)

Primera parte del desarrollo: **las 11 interfaces de la aplicación** construidas con
Flutter y Material Design 3, a partir de los bocetos y mockups de la presentación
*«EPN Clubes · De la servilleta a la IA»*.

En esta parte las pantallas **no son funcionales**: muestran datos de ejemplo fijos
(`lib/data/datos_ejemplo.dart`) y la navegación entre ellas. Los formularios, diálogos,
el selector de hora, el SnackBar y el Toast se pueden abrir, pero no guardan ni
modifican información. La lógica CRUD está en la carpeta [`../Examen`](../Examen).

- Video de las interfaces: [`video/EPN_Clubes_Proyecto_interfaces.mp4`](video/EPN_Clubes_Proyecto_interfaces.mp4)
- Documentación completa: [README principal](../README.md)

## Ejecutar

```powershell
cd Proyecto
flutter pub get
flutter run
```

O abrir la carpeta `Proyecto` en Android Studio (con los plugins Flutter y Dart),
elegir el emulador y pulsar **Run ▶**.
