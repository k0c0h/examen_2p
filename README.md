# Control de Acceso Seguro (Caso Práctico 1)

Aplicación móvil en Flutter desarrollada con arquitectura **MVVM** (`Provider` + `ChangeNotifier`) que combina validación de código de acceso, autenticación biométrica y notificaciones locales en Android.

## Funcionalidades

1. **Ingreso y validación de código de acceso** (`1234` por defecto) antes de solicitar la biometría.
2. **Control de intentos fallidos** (bloqueo tras 3 intentos fallidos con opción de reinicio).
3. **Autenticación biométrica / reconocimiento facial** mediante `local_auth` cuando el dispositivo lo admite y tiene biometría habilitada.
4. **Notificación local** con `flutter_local_notifications` al completar el acceso:
   `Inicio de sesión exitoso. Bienvenido a la aplicación`
5. **Navegación entre pantallas y cierre de sesión** desde la pantalla principal.

## Estructura MVVM (`lib/`)

- `lib/main.dart`: Configuración del `ChangeNotifierProvider` y rutas nombradas (`/` y `/principal`).
- `lib/modelos/acceso_modelo.dart`: Modelo de estado de acceso (`AccesoModelo` y `EstadoAutenticacion`).
- `lib/viewmodels/acceso_viewmodel.dart`: Lógica de validación, control de intentos, biometría, notificaciones y cierre de sesión.
- `lib/vistas/pantallas/`: `acceso_pantalla.dart` y `principal_pantalla.dart`.
- `lib/vistas/widgets/`: `campo_codigo.dart` y `tarjeta_estado.dart`.
